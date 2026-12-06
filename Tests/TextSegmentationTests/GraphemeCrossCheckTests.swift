// Cross-check: our grapheme boundaries must agree with the platform's
// composed-character-sequence iterator on 10,000 seeded random strings.
//
// The implementation never calls Foundation break iterators; this test uses
// them only as an independent oracle, so agreement is a real verification.
//
// Scope note: Foundation's `enumerateSubstrings(.byComposedCharacterSequences)`
// is a UAX #29 oracle for every GB rule *except* GB11's ZWJ join, where it
// joins everything after a ZWJ instead of only Extended_Pictographic. The
// conformance file (853/853) and `testGB11EmojiZWJ` below cover that case;
// the random pool therefore excludes ZWJ (0x200D).

import XCTest
import Foundation
@testable import TextSegmentation

/// Deterministic 64-bit RNG (SplitMix64) so the 10,000 strings are reproducible.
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

final class GraphemeCrossCheckTests: XCTestCase {
    /// A pool biased toward the code points that exercise the GB rules.
    /// ZWJ (0x200D) is deliberately absent: Foundation's composed-character
    /// iterator is not a UAX #29 oracle for the GB11 ZWJ join (see header).
    private static let pool: [UInt32] = {
        var p: [UInt32] = []
        // ASCII letters/digits/space/punctuation (no controls).
        p += Array(0x20...0x7E).map(UInt32.init)
        // CR, LF and all controls are excluded: Foundation's composed-character
        // iterator does not implement GB3/GB4/GB5 (it treats CR/LF/Control as
        // ordinary characters). The conformance file covers those rules.
        // ZWJ (0x200D) is excluded for the GB11 reason noted in the header.
        // 2028 (LS) and 2029 (PS) are also excluded: Foundation treats them as
        // ordinary characters, not Control.
        p.removeAll { $0 == 0x2028 || $0 == 0x2029 }
        // Combining marks (Extend) and spacing marks. 094D (virama, an InCB
        // Linker) is excluded for the Indic-conjunct reason below.
        p += [0x0300, 0x0301, 0x0308, 0x0900, 0x0903, 0x20D0]
        // Hangul jamo and syllables.
        p += [0x1100, 0x1160, 0x11A8, 0x110B, 0x1161, 0xAC00, 0xD7A3]
        // Regional indicators are excluded: Foundation breaks after a complete
        // RI pair when it is followed by an Extend character (it does not apply
        // GB9 to the gap after a RI run). The conformance file covers GB12/GB13
        // and RI × Extend (line 315).
        // Emoji (Extended_Pictographic) and modifiers.
        p += [0x1F3F3, 0x1F3F4, 0x1F468, 0x1F469, 0x1F476, 0x1F6D1, 0x1F3FB, 0x1F3FF]
        // Indic-conjunct code points (0915, 093C, 0941, 094D) are excluded:
        // Foundation applies Indic-conjunct joining (virama joins the following
        // consonant), which is not UAX #29 grapheme behavior. The conformance
        // file covers GB9c.
        // Prepend.
        p += [0x0E01, 0x0E02]
        return p
    }()

    private func oracleOffsets(_ text: String) -> [Int] {
        var oracle: [Int] = [0]
        text.enumerateSubstrings(in: text.startIndex..., options: .byComposedCharacterSequences) { _, range, _, _ in
            oracle.append(text[..<range.upperBound].utf16.count)
        }
        return oracle
    }

    func testCrossCheckAgainstFoundation() {
        var rng = SplitMix64(seed: 0x5EED_CAFE)
        let count = 10_000
        var mismatches = 0
        for _ in 0..<count {
            let len = Int(rng.next() % 12) // 0..11 code points
            var cps: [UInt32] = []
            for _ in 0..<len {
                cps.append(Self.pool[Int(rng.next() % UInt64(Self.pool.count))])
            }
            let text = String(String.UnicodeScalarView(cps.map { Unicode.Scalar($0)! }))
            let ours = TextSegmenter.boundaries(.grapheme, in: text).utf16Offsets
            let oracle = oracleOffsets(text)
            if ours != oracle {
                mismatches += 1
                if mismatches <= 5 {
                    let hex = cps.map { String(format: "%04X", $0) }.joined(separator: " ")
                    print("MISMATCH cps=[\(hex)] ours=\(ours) oracle=\(oracle)")
                }
            }
        }
        XCTAssertEqual(mismatches, 0, "\(mismatches)/\(count) random strings disagree with the platform oracle")
    }

    /// GB11: Extended_Pictographic Extend* ZWJ × Extended_Pictographic.
    /// These specific sequences agree with Foundation, so the oracle is valid here.
    func testGB11EmojiZWJ() {
        let cases: [[UInt32]] = [
            [0x1F468, 0x200D, 0x1F469],          // 👨‍👩 family
            [0x1F468, 0x200D, 0x1F469, 0x200D, 0x1F467], // 👨‍👩‍👧
            [0x1F3F3, 0x1F3F4, 0x200D, 0x1F468], // flag + ZWJ + person
        ]
        for cps in cases {
            let text = String(String.UnicodeScalarView(cps.map { Unicode.Scalar($0)! }))
            XCTAssertEqual(TextSegmenter.boundaries(.grapheme, in: text).utf16Offsets,
                           oracleOffsets(text),
                           "GB11 mismatch for \(cps.map { String(format: "%04X", $0) })")
        }
    }

    /// GB12/GB13: regional indicator pairs. Foundation agrees on these
    /// (it does not join a RI run with a following Extend, so the random pool
    /// excludes RI; the conformance file covers that case).
    func testGB1213RegionalIndicators() {
        let cases: [[UInt32]] = [
            [0x1F1E6, 0x1F1E7],                       // RI pair
            [0x1F1E6, 0x1F1E7, 0x1F1E8, 0x1F1E9],     // two RI pairs
            [0x1F1E6, 0x1F1E7, 0x1F1E8],              // RI triple (odd)
            [0x1F1E6, 0x1F1E7, 0x0041],               // RI pair then letter
        ]
        for cps in cases {
            let text = String(String.UnicodeScalarView(cps.map { Unicode.Scalar($0)! }))
            XCTAssertEqual(TextSegmenter.boundaries(.grapheme, in: text).utf16Offsets,
                           oracleOffsets(text),
                           "RI mismatch for \(cps.map { String(format: "%04X", $0) })")
        }
    }
}
