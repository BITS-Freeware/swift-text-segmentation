// One test per sentence rule (UAX #29, SB1 to SB998), named after the
// rule, each showing the rule deciding a break.

import XCTest
import TextSegmentation

final class SentenceBreakRuleTests: XCTestCase {
    /// SB1: sot ÷ — the text starts with a boundary.
    func testSB1() {
        XCTAssertEqual(sentenceOffsets([0x0041]), [0, 1])
    }

    /// SB2: ÷ eot — the text ends with a boundary.
    func testSB2() {
        XCTAssertEqual(sentenceOffsets([0x0041]), [0, 1])
    }

    /// SB3: CR × LF — no break between CR and LF.
    func testSB3() {
        XCTAssertEqual(sentenceOffsets([0x000D, 0x000A]), [0, 2])
    }

    /// SB4: ParaSep ÷ — break after a paragraph separator. The break is
    /// after the ParaSep; the separator itself does not break from the
    /// preceding character.
    func testSB4() {
        // LF (0x000A) is a ParaSep: "a\nb" breaks after the LF.
        XCTAssertEqual(sentenceOffsets([0x0041, 0x000A, 0x0042]), [0, 2, 3])
        // PS (0x2029).
        XCTAssertEqual(sentenceOffsets([0x0041, 0x2029, 0x0042]), [0, 2, 3])
    }

    /// SB5: no break before a Format/Extend character (it belongs to the
    /// preceding segment).
    func testSB5() {
        // Base × Extend (0x0300): no break before the mark.
        XCTAssertEqual(sentenceOffsets([0x0041, 0x0300]), [0, 2])
    }

    /// SB6: ATerm × Numeric — no break between an abbreviativeterminator
    /// and a number.
    func testSB6() {
        // ATerm (0x002E FULL STOP) × Numeric (0x0031).
        XCTAssertEqual(sentenceOffsets([0x002E, 0x0031]), [0, 2])
    }

    /// SB7: (Upper | Lower) ATerm × Upper — no break between an
    /// abbreviation and a following capital.
    func testSB7() {
        // "A.B": Lower, ATerm, Upper — no break.
        XCTAssertEqual(sentenceOffsets([0x0041, 0x002E, 0x0042]), [0, 3])
    }

    /// SB8: ATerm Close* Sp* × (¬(OLetter|Upper|Lower|ParaSep|SATerm))* Lower.
    func testSB8() {
        // "A.B. c": ATerm, Close, Space, Lower — no break before the lower.
        XCTAssertEqual(sentenceOffsets([0x0041, 0x002E, 0x0042, 0x002E, 0x0020, 0x0063]), [0, 6])
    }

    /// SB8a: SATerm Close* Sp* × (SContinue | SATerm).
    func testSB8a() {
        // ATerm followed by another SATerm (0x0021 EXCLAMATION): no break.
        XCTAssertEqual(sentenceOffsets([0x0041, 0x002E, 0x0021]), [0, 3])
    }

    /// SB9: SATerm Close* × Close — no break between a terminator and a
    /// closing punctuation.
    func testSB9() {
        // ATerm × Close (0x0029 RIGHT PARENTHESIS... actually 0x0022 is
        // not Close; use 0x0029 which is Close in UAX #29? Close is
        // Pf/Pi/Pe — use 0x00BB RIGHT-POINTING ANGLE QUOTATION MARK).
        XCTAssertEqual(sentenceOffsets([0x0041, 0x002E, 0x00BB]), [0, 3])
    }

    /// SB10: SATerm Close* Sp* × (Sp | ParaSep) — no break before a
    /// space or paragraph separator after a terminator.
    func testSB10() {
        // ATerm × Space: no break between them.
        XCTAssertEqual(sentenceOffsets([0x0041, 0x002E, 0x0020]), [0, 3])
    }

    /// SB11: SATerm Close* Sp* ParaSep? ÷ — break after a terminator.
    func testSB11() {
        // "A.B C": terminator, space, letter — break after the space.
        XCTAssertEqual(sentenceOffsets([0x0041, 0x002E, 0x0020, 0x0043]), [0, 3, 4])
    }

    /// SB998: the default — do not break.
    func testSB998() {
        // Two letters: no break (SB998 is the default no-break).
        XCTAssertEqual(sentenceOffsets([0x0041, 0x0042]), [0, 2])
    }
}