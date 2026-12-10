// TextSegmentation — UAX #29 / UAX #14 text segmentation, Unicode 18.0.0.
//
/// The kind of boundary a segmenter computes.
public enum BreakKind: String, CaseIterable, Sendable {
    case grapheme
    case word
    case sentence
    case line
}

/// The kind of a line break (UAX #14).
public enum LineBreakKind: String, CaseIterable, Sendable {
    /// A mandatory break: the line ends here whatever the width (LB4 and
    /// LB5 — after BK, CR, LF, NL, or CR LF).
    case mandatory
    /// An allowed break: the line may end here when the width runs out.
    case allowed
}

/// One line break: where it is (UTF-16 offset) and what kind it is.
public struct LineBreakOpportunity: Sendable, Equatable {
    /// The UTF-16 offset of the break: the line ends before this offset.
    public let utf16Offset: Int
    /// Whether the break is mandatory or allowed.
    public let kind: LineBreakKind

    public init(utf16Offset: Int, kind: LineBreakKind) {
        self.utf16Offset = utf16Offset
        self.kind = kind
    }
}

/// Boundary results for one segmenter run.
///
/// Offsets are relative to the start of the text the segmenter ran over:
/// `utf16Offsets` counts UTF-16 code units, `utf8Offsets` counts UTF-8
/// bytes. Both include 0 (the start) and the end of the text.
public struct BreakPositions: Sendable, Equatable {
    /// UTF-16 offsets of every boundary, including 0 and the end of the text.
    public let utf16Offsets: [Int]
    /// UTF-8 offsets of every boundary, including 0 and the end of the text.
    public let utf8Offsets: [Int]

    public init(utf16Offsets: [Int], utf8Offsets: [Int]) {
        self.utf16Offsets = utf16Offsets
        self.utf8Offsets = utf8Offsets
    }

    /// Offsets of the internal boundaries only (0 and the end excluded),
    /// in UTF-16 code units.
    public var internalOffsets: [Int] {
        Array(utf16Offsets.dropFirst().dropLast())
    }

    /// Offsets of the internal boundaries only (0 and the end excluded),
    /// in UTF-8 bytes.
    public var internalUTF8Offsets: [Int] {
        Array(utf8Offsets.dropFirst().dropLast())
    }
}

public enum TextSegmenter {
    /// Returns the boundaries of `kind` in `text`, as UTF-16 and UTF-8
    /// offsets including 0 and the end.
    public static func boundaries(_ kind: BreakKind, in text: String) -> BreakPositions {
        boundaries(kind, in: text.utf8)
    }

    /// Returns the boundaries of `kind` in `text`, as UTF-16 and UTF-8
    /// offsets relative to the start of the substring.
    public static func boundaries(_ kind: BreakKind, in text: Substring) -> BreakPositions {
        boundaries(kind, in: text.utf8)
    }

    /// Returns the boundaries of `kind` in a raw UTF-8 buffer, as UTF-16
    /// and UTF-8 offsets relative to the start of the buffer. The buffer
    /// is read through its iterator; the bytes are not copied.
    public static func boundaries<C: Sequence>(_ kind: BreakKind, in utf8: C) -> BreakPositions
    where C.Element == UInt8 {
        let cursor = UTF8Cursor(utf8)
        guard cursor.count > 0 else {
            return BreakPositions(utf16Offsets: [0], utf8Offsets: [0])
        }
        let inner = internalUTF16Offsets(kind, cursor.scalars)
        return BreakPositions(utf16Offsets: [0] + inner + [cursor.utf16Count],
                              utf8Offsets: utf8Offsets(cursor, inner: inner))
    }

    /// Returns the `String.Index` of every boundary of `kind` in `text`,
    /// including the start and the end, in ascending order.
    public static func indices(_ kind: BreakKind, in text: String) -> [String.Index] {
        indices(kind, in: text[text.startIndex..<text.endIndex])
    }

    /// Returns the `String.Index` of every boundary of `kind` in `text`,
    /// including the start and the end, in ascending order. The indices
    /// are valid for the underlying string.
    public static func indices(_ kind: BreakKind, in text: Substring) -> [String.Index] {
        let inner = Set(TextSegmenter.internalUTF16Offsets(kind, UTF8Cursor(text.utf8).scalars))
        var result: [String.Index] = []
        var pos = text.startIndex
        var utf16 = 0
        for scalar in text.unicodeScalars {
            if utf16 == 0 || inner.contains(utf16) {
                result.append(pos)
            }
            utf16 += scalar.value <= 0xFFFF ? 1 : 2
            pos = text.unicodeScalars.index(after: pos)
        }
        result.append(text.endIndex)
        return result
    }

    /// A lazy sequence of the segments of `text` split at the boundaries
    /// of `kind`. Each element is a `Substring`; slicing does not copy.
    public static func segments(_ kind: BreakKind, in text: String) -> SegmentSequence {
        segments(kind, in: text[text.startIndex..<text.endIndex])
    }

    /// A lazy sequence of the segments of `text` split at the boundaries
    /// of `kind`. Each element is a `Substring`; slicing does not copy.
    public static func segments(_ kind: BreakKind, in text: Substring) -> SegmentSequence {
        SegmentSequence(text: text, bounds: indices(kind, in: text))
    }

    /// A lazy sequence of the word-like segments of `text`: the
    /// word-boundary segments that contain at least one word-building
    /// character (a letter, a number, or an ideograph, by their
    /// Word_Break values), skipping segments of spaces, punctuation,
    /// emoji, and regional indicators (see
    /// docs/decisions/0005). Each element is a `Substring`; slicing does
    /// not copy.
    public static func wordLikeSegments(in text: String) -> WordLikeSegmentSequence {
        wordLikeSegments(in: text[text.startIndex..<text.endIndex])
    }

    /// A lazy sequence of the word-like segments of `text`; see
    /// `wordLikeSegments(in: String)`.
    public static func wordLikeSegments(in text: Substring) -> WordLikeSegmentSequence {
        WordLikeSegmentSequence(text: text, bounds: indices(.word, in: text))
    }

    /// Every line break of `text` with its kind: mandatory (LB4/LB5 — the
    /// line ends here whatever the width, after BK, CR, LF, NL, or CR LF)
    /// or allowed. Offsets are UTF-16, relative to the start of `text`.
    public static func lineBreaks(in text: String) -> [LineBreakOpportunity] {
        LineBreaker.breaks(in: text)
    }

    /// The kind of the line break ending at `utf16Offset` (relative to
    /// the start of `text`): mandatory or allowed.
    public static func lineBreakKind(at utf16Offset: Int, in text: String) -> LineBreakKind {
        LineBreaker.breakKind(at: utf16Offset, in: text)
    }

    // MARK: - Internal

    /// The internal break offsets (UTF-16, excluding 0 and the end) of the
    /// scalar array, computed by the matching breaker.
    static func internalUTF16Offsets(_ kind: BreakKind, _ cps: [UInt32]) -> [Int] {
        switch kind {
        case .grapheme: return GraphemeBreaker.internalBreaks(cps)
        case .word: return WordBreaker.internalBreaks(cps)
        case .sentence: return SentenceBreaker.internalBreaks(cps)
        case .line: return LineBreaker.internalBreaks(cps)
        }
    }

    /// Maps internal UTF-16 break offsets to UTF-8 offsets through the
    /// cursor's per-scalar widths.
    private static func utf8Offsets(_ cursor: UTF8Cursor, inner: [Int]) -> [Int] {
        var atUTF16: [Int: Int] = [:]
        atUTF16.reserveCapacity(inner.count)
        var u16 = 0
        var u8 = 0
        for cp in cursor.scalars {
            u16 += cp <= 0xFFFF ? 1 : 2
            u8 += UTF8Cursor.utf8Width(cp)
            atUTF16[u16] = u8
        }
        var result: [Int] = [0]
        result.reserveCapacity(inner.count + 1)
        for o in inner { result.append(atUTF16[o] ?? u8) }
        result.append(u8)
        return result
    }
}