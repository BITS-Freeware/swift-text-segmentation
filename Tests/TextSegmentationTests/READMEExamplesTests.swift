import XCTest
@testable import TextSegmentation

/// Verifies the examples in README.md against the real API, so the
/// documentation cannot drift from the behavior.
final class READMEExamplesTests: XCTestCase {
    func testGraphemeExample() {
        let text = "cafe\u{301}" // e + U+0301 combining acute
        XCTAssertEqual(TextSegmenter.boundaries(.grapheme, in: text).utf16Offsets,
                       [0, 1, 2, 3, 5])
    }

    func testWordExample() {
        let text = "Hello, world! This is a test."
        XCTAssertEqual(TextSegmenter.boundaries(.word, in: text).utf16Offsets,
                       [0, 5, 6, 7, 12, 13, 14, 18, 19, 21, 22, 23, 24, 28, 29])
    }

    func testSentenceExample() {
        let text = "First sentence. Second one! Third."
        XCTAssertEqual(TextSegmenter.boundaries(.sentence, in: text).utf16Offsets,
                       [0, 16, 28, 34])
    }

    func testLineExample() {
        let text = "hello world"
        XCTAssertEqual(TextSegmenter.boundaries(.line, in: text).utf16Offsets,
                       [0, 6, 11])
    }

    func testWrapExample() {
        let options = LineWrapper.Options(maxWidth: 10)
        let lines = LineWrapper.wrap("The quick brown fox", options: options)
        XCTAssertEqual(lines.map { $0.text }, ["The quick", "brown fox"])
    }

    func testDisplayWidthExample() {
        XCTAssertEqual(DisplayWidth.width(of: "hi"), 2)
        XCTAssertEqual(DisplayWidth.width(of: "\u{3042}"), 2) // あ, wide
        XCTAssertEqual(DisplayWidth.width(of: "a\u{301}"), 1) // combining mark is 0
    }
}
