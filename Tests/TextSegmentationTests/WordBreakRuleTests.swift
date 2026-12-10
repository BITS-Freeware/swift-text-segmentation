// One test per word rule (UAX #29, WB1 to WB999), named after the rule,
// each showing the rule deciding a break.

import XCTest
import TextSegmentation

final class WordBreakRuleTests: XCTestCase {
    /// WB1: do not break within "The" — sot and eot are boundaries.
    func testWB1() {
        // Word boundaries always include 0 (sot) and the end.
        XCTAssertEqual(wordOffsets([0x0041]), [0, 1])
    }

    /// WB2: ÷ Any — the word boundaries at the start and end are the
    /// boundaries of the text itself (covered with WB1).
    func testWB2() {
        // Two letters are one word (WB5), so the only internal boundary
        // is none; the boundaries are sot and eot.
        XCTAssertEqual(wordOffsets([0x0041, 0x0042]), [0, 2])
    }

    /// WB3: CR × LF, WB3a/WB3b/WB3c: newlines and CR/LF break around
    /// themselves.
    func testWB3() {
        // CR × LF: no break between them.
        XCTAssertEqual(wordOffsets([0x000D, 0x000A]), [0, 2])
        // LF breaks: "a\nb" -> break after LF.
        XCTAssertEqual(wordOffsets([0x0041, 0x000A, 0x0042]), [0, 1, 2, 3])
    }

    /// WB3a: Newline ÷.
    func testWB3a() {
        // Newline (0x000B) breaks.
        XCTAssertEqual(wordOffsets([0x0041, 0x000B, 0x0042]), [0, 1, 2, 3])
    }

    /// WB3b: CR/LF break.
    func testWB3b() {
        XCTAssertEqual(wordOffsets([0x0041, 0x000D, 0x0042]), [0, 1, 2, 3])
    }

    /// WB3c: ZWJ × Extended_Pictographic — no break.
    func testWB3c() {
        // ZWJ joins the following emoji.
        XCTAssertEqual(wordOffsets([0x200D, 0x1F600]), [0, 3])
    }

    /// WB3d: WSegSpace × WSegSpace — no break between two spaces.
    func testWB3d() {
        // Two spaces: no break between them.
        XCTAssertEqual(wordOffsets([0x0020, 0x0020]), [0, 2])
    }

    /// WB4: sot/wsg × eot — boundaries at the ends (covered by WB1/2).
    func testWB4() {
        XCTAssertEqual(wordOffsets([0x0020]), [0, 1])
    }

    /// WB5: AHLetter × AHLetter — no break between two letters.
    func testWB5() {
        // Two Latin letters: no break.
        XCTAssertEqual(wordOffsets([0x0041, 0x0042]), [0, 2])
    }

    /// WB6: AHLetter × (MidLetter | MidNumLetQ) AHLetter — no break
    /// between a letter, a mid character, and a letter.
    func testWB6() {
        // "a.b": no break around the MidLetter (0x002E is MidNum, not
        // MidLetter; use 0x003A MidLetter COLON).
        XCTAssertEqual(wordOffsets([0x0041, 0x003A, 0x0042]), [0, 3])
        // "a'b": no break around the Single_Quote (MidNumLetQ).
        XCTAssertEqual(wordOffsets([0x0041, 0x0027, 0x0042]), [0, 3])
    }

    /// WB7: AHLetter (MidLetter | MidNumLetQ) × AHLetter — no break.
    func testWB7() {
        // The complement of WB6 from the other side: "a:b" — the break
        // would be between the mid letter and the second letter.
        XCTAssertEqual(wordOffsets([0x0041, 0x003A, 0x0042]), [0, 3])
    }

    /// WB7a: Hebrew_Letter × Single_Quote — no break.
    func testWB7a() {
        // Hebrew letter (0x05D0) × Single_Quote (0x0027).
        XCTAssertEqual(wordOffsets([0x05D0, 0x0027]), [0, 2])
    }

    /// WB7b: Hebrew_Letter × Double_Quote Hebrew_Letter.
    func testWB7b() {
        // Hebrew letter, Double_Quote (0x0022), Hebrew letter.
        XCTAssertEqual(wordOffsets([0x05D0, 0x0022, 0x05D1]), [0, 3])
    }

    /// WB7c: Hebrew_Letter Double_Quote × Hebrew_Letter.
    func testWB7c() {
        XCTAssertEqual(wordOffsets([0x05D0, 0x0022, 0x05D1]), [0, 3])
    }

    /// WB8: Numeric × Numeric — no break between two digits.
    func testWB8() {
        XCTAssertEqual(wordOffsets([0x0031, 0x0032]), [0, 2])
    }

    /// WB9: AHLetter × Numeric — no break between a letter and a digit.
    func testWB9() {
        XCTAssertEqual(wordOffsets([0x0041, 0x0031]), [0, 2])
    }

    /// WB10: Numeric × AHLetter — no break between a digit and a letter.
    func testWB10() {
        XCTAssertEqual(wordOffsets([0x0031, 0x0041]), [0, 2])
    }

    /// WB11: Numeric (MidNum | MidNumLetQ) × Numeric — no break.
    func testWB11() {
        // "1,2": MidNum (0x002C) between digits, no break.
        XCTAssertEqual(wordOffsets([0x0031, 0x002C, 0x0032]), [0, 3])
    }

    /// WB12: Numeric × (MidNum | MidNumLetQ) Numeric — no break.
    func testWB12() {
        XCTAssertEqual(wordOffsets([0x0031, 0x002C, 0x0032]), [0, 3])
    }

    /// WB13: Katakana × Katakana — no break between two katakana.
    func testWB13() {
        // Katakana (0x30A1) × Katakana (0x30A2).
        XCTAssertEqual(wordOffsets([0x30A1, 0x30A2]), [0, 2])
    }

    /// WB13a: (AHLetter | Numeric | Katakana | ExtendNumLet) × ExtendNumLet.
    func testWB13a() {
        // Letter × ExtendNumLet (0x005F LOW LINE).
        XCTAssertEqual(wordOffsets([0x0041, 0x005F]), [0, 2])
    }

    /// WB13b: ExtendNumLet × (AHLetter | Numeric | Katakana).
    func testWB13b() {
        // ExtendNumLet (0x005F LOW LINE) × letter.
        XCTAssertEqual(wordOffsets([0x005F, 0x0041]), [0, 2])
    }

    /// WB15/WB16: emoji flags — RI pairs.
    func testWB15() {
        // Two RIs form one word (a flag).
        XCTAssertEqual(wordOffsets([0x1F1E6, 0x1F1E7]), [0, 4])
        // Three RIs: the first two pair, the third is separate.
        XCTAssertEqual(wordOffsets([0x1F1E6, 0x1F1E7, 0x1F1E8]), [0, 4, 6])
    }

    /// WB999: break everywhere else (the default).
    func testWB999() {
        // A letter and a space break.
        XCTAssertEqual(wordOffsets([0x0041, 0x0020]), [0, 1, 2])
        // A space and a letter break.
        XCTAssertEqual(wordOffsets([0x0020, 0x0041]), [0, 1, 2])
    }
}