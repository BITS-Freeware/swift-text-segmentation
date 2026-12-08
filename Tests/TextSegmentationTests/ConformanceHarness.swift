// Conformance harness: runs the Unicode Consortium's break test files
// (Tests/Conformance/*BreakTest.txt) against TextSegmenter and reports the
// pass count per file.
//
// Lines that fail are tracked in Tests/Conformance/expected-failures.txt,
// one "File.txt:line: reason" per line (physical line number, 1-based).
// The harness fails if an unlisted line fails, if a listed line passes, or
// if a listed line no longer exists — so the list only ever shrinks.

import XCTest
import TextSegmentation

final class ConformanceHarnessTests: XCTestCase {
    struct Case {
        var file: String
        var line: Int
        let codePoints: [UInt32]
        /// Expected internal break decisions: one per gap, true = break.
        let expectedBreaks: [Bool]
    }

    struct ExpectedFailure {
        let file: String
        let line: Int
        let reason: String
    }

    private let files: [(name: String, kind: BreakKind)] = [
        ("GraphemeBreakTest.txt", .grapheme),
        ("WordBreakTest.txt", .word),
        ("SentenceBreakTest.txt", .sentence),
        ("LineBreakTest.txt", .line),
    ]

    // MARK: Parsing

    private func conformanceURL() -> URL? {
        guard let dir = Bundle.module.url(forResource: "Conformance", withExtension: nil) else {
            return nil
        }
        return dir
    }

    private func readLines(_ name: String) -> [String] {
        guard let dir = conformanceURL(),
              let data = try? Data(contentsOf: dir.appendingPathComponent(name)),
              let text = String(data: data, encoding: .utf8) else {
            XCTFail("cannot read conformance file \(name)")
            return []
        }
        return text.components(separatedBy: "\n")
    }

    /// Parses one data line into code points and expected internal breaks.
    /// Line format: "<sym> <hex> <sym> <hex> ... <sym>" where <sym> is
    /// ÷ (break), × (no break) or ! (mandatory break).
    private func parseLine(_ raw: String) -> Case? {
        let body = raw.split(separator: "\t", maxSplits: 1).first.map(String.init) ?? raw
        let tokens = body.split(whereSeparator: \.isWhitespace).map(String.init)
        guard tokens.count >= 3, tokens.count % 2 == 1 else { return nil }
        var codePoints: [UInt32] = []
        var breaks: [Bool] = []
        for (i, token) in tokens.enumerated() {
            if i.isMultiple(of: 2) {
                guard let sym = token.unicodeScalars.first else { return nil }
                if i > 0 && i < tokens.count - 1 {
                    breaks.append(sym == "÷" || sym == "!")
                }
            } else {
                guard let cp = UInt32(token, radix: 16) else { return nil }
                codePoints.append(cp)
            }
        }
        guard breaks.count == codePoints.count - 1 else { return nil }
        return Case(file: "", line: 0, codePoints: codePoints, expectedBreaks: breaks)
    }

    private func loadCases(_ name: String) -> [Case] {
        var cases: [Case] = []
        for (index, raw) in readLines(name).enumerated() {
            let line = index + 1
            let trimmed = raw.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }
            guard var c = parseLine(raw) else {
                XCTFail("cannot parse \(name):\(line)")
                continue
            }
            c.file = name
            c.line = line
            cases.append(c)
        }
        return cases
    }

    private func loadExpectedFailures() -> [ExpectedFailure] {
        guard let dir = conformanceURL(),
              let data = try? Data(contentsOf: dir.appendingPathComponent("expected-failures.txt")),
              let text = String(data: data, encoding: .utf8) else {
            return []
        }
        var result: [ExpectedFailure] = []
        for raw in text.components(separatedBy: "\n") {
            let trimmed = raw.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }
            let parts = trimmed.split(separator: ":", maxSplits: 2).map(String.init)
            guard parts.count == 3, let line = Int(parts[1]) else {
                XCTFail("bad expected-failures entry: \(trimmed)")
                continue
            }
            result.append(ExpectedFailure(file: parts[0], line: line, reason: parts[2]))
        }
        return result
    }

    // MARK: Comparison

    private func expectedOffsets(_ c: Case) -> Set<Int> {
        var offsets = Set<Int>()
        var offset = 0
        for (i, cp) in c.codePoints.enumerated() {
            if i > 0 && c.expectedBreaks[i - 1] {
                offsets.insert(offset)
            }
            offset += cp <= 0xFFFF ? 1 : 2
        }
        return offsets
    }

    private func libraryOffsets(_ c: Case, kind: BreakKind) -> Set<Int> {
        let scalars = c.codePoints.compactMap { Unicode.Scalar($0) }
        let text = String(scalars.map(Character.init))
        return Set(TextSegmenter.boundaries(kind, in: text).internalOffsets)
    }


    private func commentRules(_ c: Case) -> [String] {
        // the first offender: re-read raw line from file to get rule comment
        guard let dir = conformanceURL(),
              let data = try? Data(contentsOf: dir.appendingPathComponent(c.file)),
              let text = String(data: data, encoding: .utf8) else { return [] }
        let lines = text.components(separatedBy: "\n")
        guard c.line >= 1 && c.line <= lines.count else { return [] }
        let raw = lines[c.line - 1]
        guard let hash = raw.firstIndex(of: "#") else { return [] }
        let comment = raw[raw.index(after: hash)...]
        var rules: [String] = []
        var search = comment.startIndex
        while let open = comment.range(of: "[", range: search..<comment.endIndex) {
            let close = comment.range(of: "]", range: open.upperBound..<comment.endIndex)
            guard let c = close else { break }
            let inner = comment[open.upperBound..<c.lowerBound]
            if inner.count >= 3 && inner.count <= 5 && inner.first!.isNumber && inner.contains(".") {
                rules.append(String(inner))
            }
            search = c.upperBound
        }
        // Comment rules are aligned to boundary positions: first is sot,
        // then one per internal gap, last is eot. Keep the internal gaps.
        guard rules.count >= 2 else { return [] }
        return Array(rules.dropFirst().dropLast())
    }

    private func firstDiff(_ c: Case, _ exp: Set<Int>, _ lib: Set<Int>) -> (index: Int, offset: Int)? {
        // walk gaps, find first gap where expected break decision differs
        var offset = 0
        for (i, cp) in c.codePoints.enumerated() {
            if i > 0 {
                let expBreak = exp.contains(offset)
                let libBreak = lib.contains(offset)
                if expBreak != libBreak {
                    return (i - 1, offset)
                }
            }
            offset += cp <= 0xFFFF ? 1 : 2
        }
        if exp.count != lib.count && !exp.isEmpty && !lib.isEmpty {
            // empty sets compared before; unreachable mostly
        }
        return nil
    }

    // MARK: Test

    func testConformance() throws {
        let expected = loadExpectedFailures()
        let expectedSet = Set(expected.map { "\($0.file):\($0.line)" })
        var dataLines: Set<String> = []
        var unlistedFailures: [String] = []
        var nowPassing: [String] = []
        var perFile: [(String, Int, Int)] = []

        let diag = ProcessInfo.processInfo.environment["LB_DIAG"] != nil
        var diagCounts: [String: Int] = [:]
        for file in files {
            let cases = loadCases(file.name)
            dataLines.formUnion(cases.map { "\($0.file):\($0.line)" })
            var passed = 0
            for c in cases {
                let ok = expectedOffsets(c) == libraryOffsets(c, kind: file.kind)
                if !ok && diag && file.name == "LineBreakTest.txt" {
                    // first differing gap
                    let expOff = expectedOffsets(c)
                    let libOff = libraryOffsets(c, kind: file.kind)
                    if let d = firstDiff(c, expOff, libOff) {
                        let rules = commentRules(c)
                        if d.index < rules.count {
                            diagCounts[rules[d.index], default: 0] += 1
                        }
                    }
                }
                if ok {
                    passed += 1
                    let key = "\(c.file):\(c.line)"
                    if expectedSet.contains(key) {
                        nowPassing.append("\(key): \(expected.first { $0.file == c.file && $0.line == c.line }!.reason)")
                    }
                } else if !expectedSet.contains("\(c.file):\(c.line)") {
                    unlistedFailures.append("\(c.file):\(c.line): failing")
                }
            }
            perFile.append((file.name, passed, cases.count))
        }

        for (name, passed, total) in perFile {
            print("conformance \(name): \(passed)/\(total) passed")
        }
        if diag {
            print("=== LB DIAG: failures by rule (first differing gap) ===")
            for (rule, count) in diagCounts.sorted(by: { $0.value > $1.value }).prefix(30) {
                print("\(count)  \(rule)")
            }
            // one example failing line per rule, so the diag is actionable
            var shown: [String: Int] = [:]
            for file in files where file.name == "LineBreakTest.txt" {
                for c in loadCases(file.name) {
                    let expOff = expectedOffsets(c); let libOff = libraryOffsets(c, kind: file.kind)
                    if expOff != libOff, let d = firstDiff(c, expOff, libOff) {
                        let rules = commentRules(c)
                        if d.index < rules.count {
                            let r = rules[d.index]
                            if shown[r, default: 0] < 3 {
                                shown[r] = shown[r, default: 0] + 1
                                print("  example \(r): \(c.file):\(c.line)")
                            }
                        }
                    }
                }
            }
        }

        // Stale entries: listed but not a data line.
        let stale = expected.filter { !dataLines.contains("\($0.file):\($0.line)") }
            .map { "\($0.file):\($0.line)" }

        if !stale.isEmpty {
            XCTFail("stale expected-failures entries (remove them):\n" + stale.joined(separator: "\n"))
        }
        if !nowPassing.isEmpty {
            XCTFail("these listed lines now pass (remove them from expected-failures.txt):\n"
                + nowPassing.joined(separator: "\n"))
        }
        if !unlistedFailures.isEmpty {
            print("=== EXPECTED-FAILURES ADDITIONS ===")
            for line in unlistedFailures { print(line) }
            print("=== END EXPECTED-FAILURES ADDITIONS ===")
            XCTFail("\(unlistedFailures.count) unlisted conformance lines fail; "
                + "add the lines above to Tests/Conformance/expected-failures.txt with a reason")
        }
    }
}
