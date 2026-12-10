// Generates the Unicode property tables in Sources/TextSegmentation/Generated/
// from the vendored Unicode Character Database files in Tests/Conformance/data/.
//
// Run from the repository root:  swift scripts/generate-tables.swift
// The generated files are committed; CI regenerates them and checks the diff
// is empty, so the committed tables always match the vendored data.

import Foundation

// MARK: - Locations

let scriptURL = URL(fileURLWithPath: CommandLine.arguments[0])
var repoRoot = scriptURL.deletingLastPathComponent().deletingLastPathComponent()
if !FileManager.default.fileExists(atPath: repoRoot.appendingPathComponent("Tests").path) {
    repoRoot = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
}
let dataDir = repoRoot.appendingPathComponent("Tests/Conformance/data")
let outDir = repoRoot.appendingPathComponent("Sources/TextSegmentation/Generated")

func readLines(_ name: String) -> [String] {
    let url = dataDir.appendingPathComponent(name)
    guard let data = try? Data(contentsOf: url),
          let text = String(data: data, encoding: .utf8) else {
        fatalError("cannot read \(url.path)")
    }
    return text.components(separatedBy: "\n")
}

// MARK: - Parsing

struct CodeRange {
    var lo: UInt32
    var hi: UInt32
    var value: String
}

func hexValue(_ s: String) -> UInt32? {
    UInt32(s.trimmingCharacters(in: .whitespaces), radix: 16)
}

/// Parses "000D" or "0300..036F" into a (lo, hi) pair.
func parseCodePoints(_ field: String) -> (UInt32, UInt32)? {
    let parts = field.split(separator: "..").map { $0.trimmingCharacters(in: .whitespaces) }
    guard let first = parts.first.flatMap(hexValue) else { return nil }
    if parts.count == 2, let last = hexValue(parts[1]) {
        return (first, last)
    }
    return (first, first)
}

/// Splits a data line on ";", dropping the comment after "#".
func fields(_ line: String) -> [String] {
    let withoutComment = line.split(separator: "#", maxSplits: 1).first.map(String.init) ?? line
    return withoutComment.split(separator: ";", omittingEmptySubsequences: true)
        .map { $0.trimmingCharacters(in: .whitespaces) }
}

// MARK: - Table specification

struct TableSpec {
    let name: String          // Swift enum name
    let source: String        // vendored data file
    let missingValue: String  // value for code points not listed
    /// When true, "<…, First>" and "<…, Last>" name entries in the data
    /// file (UnicodeData.txt style) expand into one range covering the
    /// First through the Last code point.
    let expandsFirstLast: Bool
    /// Returns the property value for a data line, or nil if the line
    /// belongs to a different property section.
    let extract: (String) -> String?

    init(name: String, source: String, missingValue: String, expandsFirstLast: Bool = false, extract: @escaping (String) -> String?) {
        self.name = name
        self.source = source
        self.missingValue = missingValue
        self.expandsFirstLast = expandsFirstLast
        self.extract = extract
    }
}

let specs: [TableSpec] = [
    TableSpec(name: "GraphemeBreak", source: "GraphemeBreakProperty.txt", missingValue: "Other") {
        fields($0).count >= 2 ? fields($0)[1] : nil
    },
    TableSpec(name: "WordBreak", source: "WordBreakProperty.txt", missingValue: "Other") {
        fields($0).count >= 2 ? fields($0)[1] : nil
    },
    TableSpec(name: "SentenceBreak", source: "SentenceBreakProperty.txt", missingValue: "Other") {
        fields($0).count >= 2 ? fields($0)[1] : nil
    },
    TableSpec(name: "LineBreak", source: "LineBreak.txt", missingValue: "XX") {
        fields($0).count >= 2 ? fields($0)[1] : nil
    },
    TableSpec(name: "SAMnMc", source: "LineBreak.txt", missingValue: "No") {
        let f = fields($0)
        guard f.count >= 2 && f[1] == "SA" else { return nil }
        // The category comment (e.g. "# Mn   [6]") names the General_Category.
        guard let hash = $0.firstIndex(of: "#") else { return nil }
        let comment = $0[$0.index(after: hash)...]
        let cat = comment.split(whereSeparator: { $0 == " " || $0 == "\t" || $0 == "#" }).first.map(String.init)
        if cat == "Mn" || cat == "Mc" { return cat! }
        return "No"
    },
    TableSpec(name: "EastAsianWidth", source: "EastAsianWidth.txt", missingValue: "N") {
        fields($0).count >= 2 ? fields($0)[1] : nil
    },
    TableSpec(name: "ExtendedPictographic", source: "emoji-data.txt", missingValue: "No") {
        let f = fields($0)
        return f.count >= 2 && f[1] == "Extended_Pictographic" ? "Yes" : nil
    },
    // A code point is unassigned (Cn) exactly when it is absent from
    // UnicodeData.txt, which lists every assigned code point. So the listed
    // ranges are "No" and the complement (missingValue) is "Yes".
    TableSpec(name: "Unassigned", source: "UnicodeData.txt", missingValue: "Yes") { _ in
        return "No"
    },
    TableSpec(name: "IndicConjunctBreak", source: "DerivedCoreProperties.txt", missingValue: "None") {
        let f = fields($0)
        return f.count >= 3 && f[1] == "InCB" ? f[2] : nil
    },
    // The General_Category of each code point (UnicodeData.txt field 2;
    // the format is codepoint;name;category;...), used by the word-like
    // helper to recognise ideographs, which UAX #29 leaves as
    // Word_Break=Other. UnicodeData.txt lists the CJK ideograph blocks
    // as "<…, First>" / "<…, Last>" name pairs, so this spec expands
    // them into one range per pair.
    TableSpec(name: "GeneralCategory", source: "UnicodeData.txt", missingValue: "Cn", expandsFirstLast: true) {
        let f = fields($0)
        return f.count >= 3 ? f[2] : nil
    },
]

// MARK: - Generation

func buildTable(_ spec: TableSpec) -> (values: [String], ranges: [CodeRange]) {
    var explicit: [CodeRange] = []
    // For specs that expand "<…, First>" / "<…, Last>" pairs: the First
    // code point is remembered, and the pair is emitted as one range when
    // the Last line arrives.
    var pendingFirst: (lo: UInt32, value: String)?
    for line in readLines(spec.source) {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }
        let f = fields(line)
        guard f.count >= 2, let (lo, hi) = parseCodePoints(f[0]) else {
            fatalError("bad data line in \(spec.source): \(line)")
        }
        guard let value = spec.extract(line) else { continue }
        if spec.expandsFirstLast {
            // UnicodeData.txt names the two ends of a block as
            // "<…, First>" and "<…, Last>"; join them into one range.
            if trimmed.contains("First>") {
                pendingFirst = (lo, value)
                continue
            }
            if trimmed.contains("Last>") {
                if let first = pendingFirst, first.lo <= lo {
                    explicit.append(CodeRange(lo: first.lo, hi: lo, value: value))
                    pendingFirst = nil
                    continue
                }
                pendingFirst = nil
                continue
            }
        }
        explicit.append(CodeRange(lo: lo, hi: hi, value: value))
    }

    // Tile the whole code point space: listed ranges plus the complement,
    // which takes the missing value.
    explicit.sort { $0.lo < $1.lo }
    var ranges: [CodeRange] = []
    var cursor: UInt32 = 0
    for r in explicit {
        if r.lo > cursor {
            ranges.append(CodeRange(lo: cursor, hi: r.lo - 1, value: spec.missingValue))
        }
        ranges.append(r)
        cursor = r.hi + 1
    }
    if cursor <= 0x10FFFF {
        ranges.append(CodeRange(lo: cursor, hi: 0x10FFFF, value: spec.missingValue))
    }

    // Merge adjacent ranges that share a value (keeps complement-heavy
    // tables like Unassigned compact).
    var merged: [CodeRange] = []
    for r in ranges {
        if let last = merged.last, last.value == r.value, last.hi + 1 == r.lo {
            merged[merged.count - 1].hi = r.hi
        } else {
            merged.append(r)
        }
    }
    ranges = merged

    var values = Set(ranges.map { $0.value })
    values.insert(spec.missingValue)
    let sorted = values.sorted()
    return (sorted, ranges)
}

func emit(_ spec: TableSpec, values: [String], ranges: [CodeRange]) {
    let codeOf = Dictionary(uniqueKeysWithValues: values.enumerated().map { ($1, $0) })
    // Ranges are emitted as a string literal decoded once at first use:
    // a typed array literal of this size (LineBreak has ~10k ranges) can
    // take the compiler past its memory on Linux.
    var literal = ""
    for r in ranges {
        literal += String(r.lo, radix: 16, uppercase: true)
        literal += " "
        literal += String(r.hi, radix: 16, uppercase: true)
        literal += " \(codeOf[r.value]!)\n"
    }
    let valuesLiteral = values.map { "            \"\($0)\"," }.joined(separator: "\n")
    // Escape the literal for embedding in a Swift string literal.
    let literalEscaped = literal
        .replacingOccurrences(of: "\\", with: "\\\\")
        .replacingOccurrences(of: "\"", with: "\\\"")
        .replacingOccurrences(of: "\n", with: "\\n")
    let out = """
    // Generated by scripts/generate-tables.swift — do not edit.
    // Source: Tests/Conformance/data/\(spec.source) (Unicode 18.0.0)

    enum \(spec.name) {
        /// Property values, in code order.
        static let values: [String] = [
    \(valuesLiteral)
        ]

        /// (start, end, value code) ranges, sorted and covering 0000..10FFFF.
        /// Decoded from a string literal at first use.
        static let ranges: [(lo: UInt32, hi: UInt32, value: UInt8)] = decodeRanges()

        private static func decodeRanges() -> [(lo: UInt32, hi: UInt32, value: UInt8)] {
            let text = "\(literalEscaped)"
            var result: [(lo: UInt32, hi: UInt32, value: UInt8)] = []
            result.reserveCapacity(\(ranges.count))
            text.split(separator: "\\n").forEach { line in
                let f = line.split(separator: " ")
                guard f.count == 3,
                      let lo = UInt32(f[0], radix: 16),
                      let hi = UInt32(f[1], radix: 16),
                      let value = UInt8(f[2]) else { return }
                result.append((lo, hi, value))
            }
            return result
        }

        /// The property value code for a code point.
        static func value(_ codePoint: UInt32) -> UInt8 {
            var lo = 0, hi = ranges.count - 1
            while lo <= hi {
                let mid = (lo + hi) / 2
                if codePoint < ranges[mid].lo { hi = mid - 1 }
                else if codePoint > ranges[mid].hi { lo = mid + 1 }
                else { return ranges[mid].value }
            }
            return 0 // unreachable: ranges cover 0000..10FFFF
        }
    }
    """
    let url = outDir.appendingPathComponent("\(spec.name)Table.swift")
    do {
        try out.write(to: url, atomically: true, encoding: .utf8)
    } catch {
        fatalError("cannot write \(url.path): \(error)")
    }
    print("generated \(url.lastPathComponent): \(ranges.count) ranges, \(values.count) values")
}

do {
    try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
} catch {
    fatalError("cannot create \(outDir.path): \(error)")
}
for spec in specs {
    let (values, ranges) = buildTable(spec)
    emit(spec, values: values, ranges: ranges)
}
print("done: \(specs.count) tables")