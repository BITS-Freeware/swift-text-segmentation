// Line-break kinds (mandatory vs allowed) and the wrapper ending a line
// at every mandatory break whatever the width.

import XCTest
import TextSegmentation

final class LineBreakKindTests: XCTestCase {
    func testMandatoryBreaksAfterHardBreaks() {
        // LB4/LB5: a break after BK, CR, LF, NL, or CR LF is mandatory.
        // Offsets are cumulative UTF-16: "a\nb" breaks after "a\n" (2).
        let cases: [(String, [Int])] = [
            ("a\nb", [2]),
            ("a\rb", [2]),
            ("a\u{0085}b", [2]),           // NEL
            ("a\r\nb", [3]),               // CR LF is one mandatory break
            ("a\u{2028}b", [2]),           // LS (treated as NL)
        ]
        for (text, expected) in cases {
            let breaks = TextSegmenter.lineBreaks(in: text)
            let mandatory = breaks.filter { $0.kind == .mandatory }.map { $0.utf16Offset }
            XCTAssertEqual(mandatory, expected, "mandatory breaks in \(text.unicodeScalars.map { String(format: "%04X", $0.value) })")
        }
    }

    func testAllowedBreaksAreNotMandatory() {
        // A space is an allowed break, never mandatory.
        let breaks = TextSegmenter.lineBreaks(in: "a b")
        XCTAssertFalse(breaks.isEmpty)
        for b in breaks {
            XCTAssertEqual(b.kind, .allowed)
        }
    }

    func testMandatoryBreakKinds() {
        XCTAssertEqual(TextSegmenter.lineBreakKind(at: 2, in: "a\nb"), .mandatory)
        XCTAssertEqual(TextSegmenter.lineBreakKind(at: 2, in: "a\rb"), .mandatory)
        XCTAssertEqual(TextSegmenter.lineBreakKind(at: 3, in: "a\r\nb"), .mandatory)
        XCTAssertEqual(TextSegmenter.lineBreakKind(at: 2, in: "a b"), .allowed)
    }

    func testWrapperEndsLineAtMandatoryBreak() {
        // A newline ends the line whatever the width.
        let lines = LineWrapper.wrap("a\nb", options: .init(maxWidth: 80))
        XCTAssertEqual(lines.map { $0.text }, ["a", "b"])
    }

    func testWrapperEndsLineAtCRLF() {
        let lines = LineWrapper.wrap("a\r\nb", options: .init(maxWidth: 80))
        XCTAssertEqual(lines.map { $0.text }, ["a", "b"])
    }

    func testWrapperEndsLineAtNEL() {
        let lines = LineWrapper.wrap("a\u{0085}b", options: .init(maxWidth: 80))
        XCTAssertEqual(lines.map { $0.text }, ["a", "b"])
    }

    func testWrapperStillBreaksAtAllowedBreaks() {
        // Without a hard break, wrapping still happens at the width limit.
        let text = String(repeating: "word ", count: 30)
        let lines = LineWrapper.wrap(text, options: .init(maxWidth: 20))
        XCTAssertGreaterThan(lines.count, 1)
        for line in lines {
            XCTAssertLessThanOrEqual(line.width, 20)
        }
    }

    func testMandatoryBreakWithTrailingContent() {
        // A hard break in the middle of a long run ends the line there.
        let text = "aaaaaaaaaa\nbbbbbbbbbb"
        let lines = LineWrapper.wrap(text, options: .init(maxWidth: 5))
        XCTAssertEqual(lines.map { $0.text }, ["aaaaaaaaaa", "bbbbbbbbbb"])
    }
}