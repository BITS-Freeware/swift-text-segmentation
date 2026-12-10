// Shared helper for the per-rule tests: builds a string from code points
// and reports the grapheme cluster boundaries as UTF-16 offsets.

import Foundation
import TextSegmentation

/// The grapheme cluster boundaries (UTF-16 offsets, including 0 and the
/// end) of the code points, as the library computes them.
func graphemeOffsets(_ cps: [UInt32]) -> [Int] {
    let text = String(String.UnicodeScalarView(cps.map { Unicode.Scalar($0)! }))
    return TextSegmenter.boundaries(.grapheme, in: text).utf16Offsets
}

/// The word boundaries (UTF-16 offsets, including 0 and the end).
func wordOffsets(_ cps: [UInt32]) -> [Int] {
    let text = String(String.UnicodeScalarView(cps.map { Unicode.Scalar($0)! }))
    return TextSegmenter.boundaries(.word, in: text).utf16Offsets
}

/// The sentence boundaries (UTF-16 offsets, including 0 and the end).
func sentenceOffsets(_ cps: [UInt32]) -> [Int] {
    let text = String(String.UnicodeScalarView(cps.map { Unicode.Scalar($0)! }))
    return TextSegmenter.boundaries(.sentence, in: text).utf16Offsets
}

/// The line-break opportunities (UTF-16 offsets, including 0 and the end).
func lineOffsets(_ cps: [UInt32]) -> [Int] {
    let text = String(String.UnicodeScalarView(cps.map { Unicode.Scalar($0)! }))
    return TextSegmenter.boundaries(.line, in: text).utf16Offsets
}