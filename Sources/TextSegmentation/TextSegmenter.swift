// TextSegmentation — UAX #29 / UAX #14 text segmentation, Unicode 18.0.0.
//
/// The kind of boundary a segmenter computes.
public enum BreakKind: String, CaseIterable, Sendable {
    case grapheme
    case word
    case sentence
    case line
}

/// Boundary results for one segmenter run.
public struct BreakPositions: Sendable, Equatable {
    /// UTF-16 offsets of every boundary, including 0 and the end of the text.
    public let utf16Offsets: [Int]

    /// Offsets of the internal boundaries only (0 and the end excluded).
    public var internalOffsets: [Int] {
        utf16Offsets.dropFirst().dropLast().map { $0 }
    }
}

public enum TextSegmenter {
    /// Returns the boundaries of `kind` in `text`, as UTF-16 offsets
    /// including 0 and the end.
    ///
    public static func boundaries(_ kind: BreakKind, in text: String) -> BreakPositions {
        let cps = text.unicodeScalars.map { $0.value }
        guard !cps.isEmpty else {
            return BreakPositions(utf16Offsets: [0])
        }
        switch kind {
        case .grapheme:
            let inner = GraphemeBreaker.internalBreaks(cps)
            return BreakPositions(utf16Offsets: [0] + inner + [text.utf16.count])
        case .word:
            let inner = WordBreaker.internalBreaks(cps)
            return BreakPositions(utf16Offsets: [0] + inner + [text.utf16.count])
        case .sentence:
            let inner = SentenceBreaker.internalBreaks(cps)
            return BreakPositions(utf16Offsets: [0] + inner + [text.utf16.count])
        case .line:
            let inner = LineBreaker.internalBreaks(cps)
            return BreakPositions(utf16Offsets: [0] + inner + [text.utf16.count])
        }
    }
}
