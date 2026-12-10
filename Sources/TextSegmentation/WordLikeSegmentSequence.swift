// WordLikeSegments — a lazy sequence of the word-like segments of one
// text: the word-boundary segments whose scalars contain at least one
// word-building character (see docs/decisions/0005). Segments made only
// of spaces, punctuation, emoji, or regional indicators are skipped.
// Elements are Substrings of the underlying text; iterating does not
// copy the text.

/// A lazy sequence over the word-like segments of a text. Created by
/// `TextSegmenter.wordLikeSegments(_:in:)`.
public struct WordLikeSegmentSequence: Sequence {
    let text: Substring
    let bounds: [String.Index]

    public func makeIterator() -> Iterator {
        Iterator(text: text, bounds: bounds)
    }

    public struct Iterator: IteratorProtocol {
        let text: Substring
        let bounds: [String.Index]
        var index = 0

        public mutating func next() -> Substring? {
            while index + 1 < bounds.count {
                defer { index += 1 }
                let seg = text[bounds[index]..<bounds[index + 1]]
                if WordBreaker.isWordLike(seg.unicodeScalars) {
                    return seg
                }
            }
            return nil
        }
    }
}