import XCTest
@testable import TextSegmentation

final class DisplayWidthTests: XCTestCase {
    // MARK: - Width classes

    func testNarrowIsOne() {
        XCTAssertEqual(DisplayWidth.width(0x41), 1) // A
        XCTAssertEqual(DisplayWidth.width(0x7A), 1) // z
    }

    func testEastAsianWideIsTwo() {
        XCTAssertEqual(DisplayWidth.width(0x4E00), 2) // 一 (W)
        XCTAssertEqual(DisplayWidth.width(0x3042), 2) // あ (W)
    }

    func testHalfwidthIsOne() {
        XCTAssertEqual(DisplayWidth.width(0xFF61), 1) // HALFWIDTH A (H)
        XCTAssertEqual(DisplayWidth.width(0xFF71), 1) // HALFWIDTH a (H)
    }

    func testFullwidthIsTwo() {
        XCTAssertEqual(DisplayWidth.width(0xFF21), 2) // Ａ (F)
        XCTAssertEqual(DisplayWidth.width(0xFF10), 2) // ０ (F)
    }

    func testCombiningMarkIsZero() {
        XCTAssertEqual(DisplayWidth.width(0x0301), 0) // ́ (Extend)
        XCTAssertEqual(DisplayWidth.width(0x0900), 0) // Devanagari sign (Extend)
    }

    func testZeroWidthIsZero() {
        XCTAssertEqual(DisplayWidth.width(0x200B), 0) // ZWSP
        XCTAssertEqual(DisplayWidth.width(0x200C), 0) // ZWNJ
        XCTAssertEqual(DisplayWidth.width(0x200D), 0) // ZWJ
        XCTAssertEqual(DisplayWidth.width(0xFEFF), 0) // BOM
    }

    func testEmojiIsTwo() {
        XCTAssertEqual(DisplayWidth.width(0x1F600), 2) // 😀
        XCTAssertEqual(DisplayWidth.width(0x2764), 2) // ❤ (extended pictographic)
    }

    func testClusterWidthIgnoresCombining() {
        // "é" = e + ́ (U+0065 U+0301)
        let cluster: [UInt32] = [0x65, 0x301]
        XCTAssertEqual(DisplayWidth.width(of: cluster), 1)
    }

    func testStringWidth() {
        XCTAssertEqual(DisplayWidth.width(of: "abc"), 3)
        XCTAssertEqual(DisplayWidth.width(of: "一"), 2)
        XCTAssertEqual(DisplayWidth.width(of: "a一"), 3)
    }

    func testClusterCount() {
        XCTAssertEqual(DisplayWidth.clusterCount(of: "abc"), 3)
        XCTAssertEqual(DisplayWidth.clusterCount(of: "é"), 1) // e + combining
        XCTAssertEqual(DisplayWidth.clusterCount(of: ""), 0)
    }
}

final class LineWrapperTests: XCTestCase {
    // MARK: - Basic wrapping (columns)

    func testWrapsAtWordBoundary() {
        // "hello world" at 6 columns. UAX #14 breaks after the space
        // (LB20); the trailing space is trimmed from the rendered line,
        // so the lines are "hello" (5) and "world" (5).
        let lines = LineWrapper.wrap("hello world",
                                     options: .init(maxWidth: 6))
        XCTAssertEqual(lines.map { $0.text }, ["hello", "world"])
        XCTAssertEqual(lines.map { $0.width }, [5, 5])
    }

    func testSingleLineWhenItFits() {
        let lines = LineWrapper.wrap("hi", options: .init(maxWidth: 10))
        XCTAssertEqual(lines.count, 1)
        XCTAssertEqual(lines[0].text, "hi")
    }

    func testWideCharsCountDouble() {
        // "一一" = two wide chars = 4 columns. At maxWidth 3, each wide
        // char is its own line (a single cluster wider than the limit).
        let lines = LineWrapper.wrap("一一", options: .init(maxWidth: 3))
        XCTAssertEqual(lines.map { $0.text }, ["一", "一"])
        XCTAssertEqual(lines.map { $0.width }, [2, 2])
    }

    func testMixedNarrowAndWide() {
        // "a一b" = 1 + 2 + 1 = 4 columns. At maxWidth 3: "a一" (3) fits,
        // "a一b" (4) does not, break after "a一".
        let lines = LineWrapper.wrap("a一b", options: .init(maxWidth: 3))
        XCTAssertEqual(lines.map { $0.text }, ["a一", "b"])
        XCTAssertEqual(lines.map { $0.width }, [3, 1])
    }

    // MARK: - Cluster unit

    func testWrapsInClusters() {
        // "hello world" = 11 clusters. At maxWidth 5 clusters: "hello"
        // (5) fits, break after "hello".
        let lines = LineWrapper.wrap("hello world",
                                     options: .init(maxWidth: 5, unit: .clusters))
        XCTAssertEqual(lines.map { $0.text }, ["hello", "world"])
        XCTAssertEqual(lines.map { $0.width }, [5, 5])
    }

    // MARK: - breakInsideWord

    func testBreakInsideWordSplitsLongWord() {
        // "abcdefghij" (10 chars, no break opportunities) at maxWidth 4.
        // Without breakInsideWord, the whole word is one line (10 wide).
        // With breakInsideWord, it breaks at 4.
        let noBreak = LineWrapper.wrap("abcdefghij",
                                       options: .init(maxWidth: 4))
        XCTAssertEqual(noBreak.count, 1)
        XCTAssertEqual(noBreak[0].width, 10)

        let withBreak = LineWrapper.wrap("abcdefghij",
                                         options: .init(maxWidth: 4,
                                                        breakInsideWord: true))
        XCTAssertEqual(withBreak.map { $0.text }, ["abcd", "efgh", "ij"])
        XCTAssertEqual(withBreak.map { $0.width }, [4, 4, 2])
    }

    // MARK: - Invariant: seeded random text

    /// A deterministic PRNG (SplitMix64) so the test is reproducible.
    private struct SplitMix64 {
        var state: UInt64
        mutating func next() -> UInt64 {
            state &+= 0x9E3779B97F4A7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
            z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
            return z ^ (z >> 31)
        }
    }

    /// Build a random string of space-separated words, each word no
    /// wider than `limit` in the given unit, from a fixed pool of
    /// narrow, wide, and combining code points. Bounded words make the
    /// invariant meaningful: with `breakInsideWord` false, no line may
    /// exceed the limit (the only over-wide case is a single over-wide
    /// cluster).
    private func randomText(seed: UInt64, words: Int, limit: Int,
                            unit: LineWrapper.WidthUnit) -> String {
        var rng = SplitMix64(state: seed)
        let pool: [UInt32] = [
            0x41, 0x42, 0x65, 0x7A,      // narrow (1 col, 1 cluster)
            0x4E00, 0xFF21,              // wide / fullwidth (2 col, 1 cluster)
            0x0301,                      // combining mark (0 col, 1 cluster)
        ]
        let colWidths: [Int] = [1, 1, 1, 1, 2, 2, 0]
        var scalars: [Unicode.Scalar] = []
        for _ in 0..<words {
            var cols = 0
            var clusters = 0
            var count = 0
            // Fill a word, never exceeding the limit in the unit.
            while count < 16 {
                let i = Int(rng.next() % UInt64(pool.count))
                let cw = colWidths[i]
                let cc = 1
                let fits = unit == .columns
                    ? (cols + cw <= limit)
                    : (clusters + cc <= limit)
                if !fits { count += 1; continue }
                scalars.append(Unicode.Scalar(pool[i])!)
                cols += cw
                clusters += cc
                count += 1
            }
            scalars.append(Unicode.Scalar(0x20)!) // space between words
        }
        return String(scalars.map { Character($0) })
    }

    func testRandomTextNeverExceedsLimit() {
        let limit = 12
        for seed in 0..<50 {
            let text = randomText(seed: UInt64(seed), words: 40, limit: limit,
                                  unit: .columns)
            let lines = LineWrapper.wrap(text, options: .init(maxWidth: limit))
            for line in lines {
                // Every word is <= limit in columns, so no line may exceed it.
                XCTAssertLessThanOrEqual(line.width, limit,
                    "seed \(seed): line '\(line.text)' width \(line.width) > \(limit)")
            }
        }
    }

    func testRandomTextClustersUnit() {
        for seed in 0..<20 {
            let text = randomText(seed: UInt64(seed), words: 30, limit: 8,
                                  unit: .clusters)
            let maxWidth = 8
            let lines = LineWrapper.wrap(text,
                                         options: .init(maxWidth: maxWidth,
                                                        unit: .clusters))
            for line in lines {
                // In cluster units each cluster is 1; a word of up to 8
                // clusters fits, so no line exceeds the limit.
                XCTAssertLessThanOrEqual(line.width, maxWidth,
                    "seed \(seed): cluster line \(line.width) > \(maxWidth)")
            }
        }
    }

    func testSingleOverWideClusterFormsOwnLine() {
        // A single wide char (2 cols) at limit 1 is wider than the
        // limit on its own; it forms a line by itself and exceeds the
        // limit (the only allowed exception).
        let lines = LineWrapper.wrap("一", options: .init(maxWidth: 1))
        XCTAssertEqual(lines.count, 1)
        XCTAssertEqual(lines[0].text, "一")
        XCTAssertEqual(lines[0].width, 2)
    }
}
