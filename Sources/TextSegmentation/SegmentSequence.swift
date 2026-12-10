// SegmentSequence — a lazy sequence of the segments of one text, split at
// the boundaries of one BreakKind. Elements are Substrings of the
// underlying text, so iterating does not copy the text.

/// A lazy sequence over the segments between consecutive boundary
/// indices. Created by `TextSegmenter.segments(_:in:)`.
public struct SegmentSequence: Sequence {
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
            guard index + 1 < bounds.count else { return nil }
            defer { index += 1 }
            return text[bounds[index]..<bounds[index + 1]]
        }
    }
}