// Word-like segments: a word segment is word-like when it contains a
// letter, a number, or an ideograph (docs/decisions/0005). Segments of
// spaces, punctuation, emoji, and regional indicators are skipped.

import XCTest
import TextSegmentation

final class WordLikeSegmentTests: XCTestCase {
    private func words(_ text: String) -> [String] {
        Array(TextSegmenter.wordLikeSegments(in: text)).map(String.init)
    }

    func testLatinWords() {
        XCTAssertEqual(words("The quick brown fox"), ["The", "quick", "brown", "fox"])
    }

    func testPunctuationAndSpacesSkipped() {
        XCTAssertEqual(words("hello, world!"), ["hello", "world"])
        XCTAssertEqual(words("..."), [])
        XCTAssertEqual(words("   "), [])
        XCTAssertEqual(words(""), [])
    }

    func testNumbersAreWordLike() {
        XCTAssertEqual(words("123 apples"), ["123", "apples"])
        XCTAssertEqual(words("3.14"), ["3.14"])
    }

    func testHyphenatedAndApostropheWordsStayWhole() {
        // WB13a/WB13b keep the apostrophe with the word; WB21 breaks
        // after a hyphen, so "well-known" is two word-like segments.
        XCTAssertEqual(words("don't"), ["don't"])
        XCTAssertEqual(words("well-known"), ["well", "known"])
    }

    func testIdeographs() {
        // UAX #29 leaves CJK ideographs as Word_Break=Other, so each is
        // its own word segment; the helper keeps them because they are
        // letters by General_Category (docs/decisions/0005). Katakana is
        // Word_Break=Katakana, so a run of kana is one segment (WB13).
        XCTAssertEqual(words("中文 テスト"), ["中", "文", "テスト"])
        XCTAssertEqual(words("日本語"), ["日", "本", "語"])
    }

    func testEmojiSkipped() {
        XCTAssertEqual(words("hi 👋 there"), ["hi", "there"])
        XCTAssertEqual(words("👋"), [])
    }

    func testRegionalIndicatorSkipped() {
        XCTAssertEqual(words("🇺🇸 flag"), ["flag"])
    }

    func testSubstringAndStringAgree() {
        let text = "one two three"
        let sub = text[...]
        XCTAssertEqual(Array(TextSegmenter.wordLikeSegments(in: sub)).map(String.init),
                       words(text))
    }

    func testJoinedSegmentsAreSubstringsOfText() {
        let text = "alpha, beta! gamma."
        for seg in TextSegmenter.wordLikeSegments(in: text) {
            XCTAssertTrue(text.contains(String(seg)))
        }
    }
}