// Agreement test: the three offset forms (String.Index, UTF-16, UTF-8),
// the segment sequence, and the raw UTF-8 buffer form must all describe
// the same boundaries on 10,000 seeded strings and every conformance line.

import XCTest
import Foundation
@testable import TextSegmentation

private struct SplitMix64: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

final class APIAgreementTests: XCTestCase {
    /// A pool that exercises every kind of boundary, including astral
    /// scalars, combining marks, and CR/LF.
    private static let pool: [UInt32] = {
        var p: [UInt32] = []
        p += Array(0x20...0x7E).map(UInt32.init)      // ASCII
        p += [0x0D, 0x0A, 0x85, 0x2028, 0x2029]       // controls and separators
        p += [0x0300, 0x0301, 0x0308, 0x0900, 0x0903] // combining marks
        p += [0x0E01, 0x0E02]                         // prepend
        p += [0x1100, 0x1160, 0x11A8, 0xAC00]         // Hangul
        p += [0x200D, 0x200B, 0x2060]                 // ZWJ, ZWSP, word joiner
        p += [0x1F600, 0x1F680, 0x2764]               // astral emoji
        p += [0x1F3F4, 0x1F1E6, 0x1F1E8]              // flags / regional indicators
        p += [0x4E00, 0x4E8C, 0xFF21, 0x3001, 0x3002] // CJK
        p += [0x00AB, 0x00BB, 0x201C, 0x201D]         // quotes
        return p
    }()

    private func makeString(rng: inout SplitMix64) -> String {
        let len = Int(rng.next() % 14)
        var cps: [UInt32] = []
        for _ in 0..<len {
            cps.append(Self.pool[Int(rng.next() % UInt64(Self.pool.count))])
        }
        return String(String.UnicodeScalarView(cps.map { Unicode.Scalar($0)! }))
    }

    /// Checks that utf16Offsets, utf8Offsets, String.Index values, the
    /// segment sequence, and the raw UTF-8 buffer form all describe the
    /// same boundaries.
    private func checkAgreement(_ kind: BreakKind, text: String) {
        let positions = TextSegmenter.boundaries(kind, in: text)
        let indices = TextSegmenter.indices(kind, in: text)
        let segments = Array(TextSegmenter.segments(kind, in: text))

        // Counts must line up.
        XCTAssertEqual(positions.utf16Offsets.first, 0)
        XCTAssertEqual(positions.utf16Offsets.last, text.utf16.count)
        XCTAssertEqual(positions.utf8Offsets.first, 0)
        XCTAssertEqual(positions.utf8Offsets.last, text.utf8.count)
        XCTAssertEqual(positions.utf16Offsets.count, positions.utf8Offsets.count)
        XCTAssertEqual(indices.count, positions.utf16Offsets.count)
        XCTAssertEqual(segments.count, positions.utf16Offsets.count - 1)

        // The segments must join back to the whole text, and the running
        // UTF-16 and UTF-8 sums of the segments must reproduce the offset
        // arrays one boundary at a time.
        var joined = ""
        var u16 = 0
        var u8 = 0
        for (n, seg) in segments.enumerated() {
            joined += seg
            u16 += seg.utf16.count
            u8 += seg.utf8.count
            XCTAssertEqual(positions.utf16Offsets[n + 1], u16, "utf16 offset \(n + 1)")
            XCTAssertEqual(positions.utf8Offsets[n + 1], u8, "utf8 offset \(n + 1)")
            // The index must be the start of its segment, and the text up
            // to the next index must have exactly the cumulative UTF-16
            // length of the segments so far.
            XCTAssertEqual(indices[n], seg.startIndex, "index \(n)")
            XCTAssertEqual(text[text.startIndex..<indices[n + 1]].utf16.count,
                           u16, "index utf16 \(n + 1)")
        }
        XCTAssertEqual(joined, text)
        XCTAssertEqual(indices.last, text.endIndex)

        // The raw UTF-8 buffer form must agree with the String form.
        let fromBuffer = TextSegmenter.boundaries(kind, in: Array(text.utf8))
        XCTAssertEqual(fromBuffer.utf16Offsets, positions.utf16Offsets)
        XCTAssertEqual(fromBuffer.utf8Offsets, positions.utf8Offsets)

        // The Substring form must agree when it spans the whole text.
        let fromSub = TextSegmenter.boundaries(kind, in: text[...])
        XCTAssertEqual(fromSub.utf16Offsets, positions.utf16Offsets)
        XCTAssertEqual(fromSub.utf8Offsets, positions.utf8Offsets)
    }

    func testAgreementOnSeededStrings() {
        var rng = SplitMix64(seed: 0x5EED_BEEF)
        for kind in BreakKind.allCases {
            for _ in 0..<10_000 {
                checkAgreement(kind, text: makeString(rng: &rng))
            }
        }
    }

    func testAgreementOnConformanceLines() throws {
        guard let dir = Bundle.module.url(forResource: "Conformance", withExtension: nil) else {
            XCTFail("no conformance dir")
            return
        }
        var checked = 0
        for name in ["GraphemeBreakTest.txt", "WordBreakTest.txt", "SentenceBreakTest.txt"] {
            guard let data = try? Data(contentsOf: dir.appendingPathComponent(name)),
                  let content = String(data: data, encoding: .utf8) else {
                XCTFail("cannot read \(name)")
                continue
            }
            for raw in content.components(separatedBy: "\n") {
                let trimmed = raw.trimmingCharacters(in: .whitespaces)
                if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }
                let body = raw.split(separator: "\t").first.map(String.init) ?? raw
                let tokens = body.split(whereSeparator: \.isWhitespace).map(String.init)
                guard tokens.count >= 3, tokens.count % 2 == 1 else { continue }
                var cps: [UInt32] = []
                for (i, token) in tokens.enumerated() where !i.isMultiple(of: 2) {
                    guard let cp = UInt32(token, radix: 16) else { continue }
                    cps.append(cp)
                }
                guard !cps.isEmpty else { continue }
                let text = String(String.UnicodeScalarView(cps.map { Unicode.Scalar($0)! }))
                let kind: BreakKind = name == "GraphemeBreakTest.txt" ? .grapheme
                    : name == "WordBreakTest.txt" ? .word : .sentence
                checkAgreement(kind, text: text)
                checked += 1
            }
        }
        XCTAssertGreaterThan(checked, 3000)
    }
}