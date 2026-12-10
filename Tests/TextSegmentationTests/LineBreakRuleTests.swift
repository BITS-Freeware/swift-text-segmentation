// One test per line-break rule (UAX #14, LB1 to LB31, with the lettered
// subrules as their own tests), named after the rule, each showing the
// rule deciding a break. Offsets are UTF-16, including 0 and the end.

import XCTest
import TextSegmentation

final class LineBreakRuleTests: XCTestCase {
    /// LB1: never break within a hard break; break after it.
    func testLB1() {
        // LF (0x000A) is a hard break: "a\nb" breaks after it.
        XCTAssertEqual(lineOffsets([0x0041, 0x000A, 0x0042]), [0, 2, 3])
    }

    /// LB2: break before and after a hard break (no break inside CR LF).
    func testLB2() {
        // CR LF is one hard break: no break between CR and LF.
        XCTAssertEqual(lineOffsets([0x0041, 0x000D, 0x000A, 0x0042]), [0, 3, 4])
    }

    /// LB3: no break before Space.
    func testLB3() {
        // "a b": no break between the letter and the space.
        XCTAssertEqual(lineOffsets([0x0041, 0x0020, 0x0042]), [0, 2, 3])
    }

    /// LB4: BK ÷ — break after a line separator (BK).
    func testLB4() {
        // BK (0x000B) is a hard break.
        XCTAssertEqual(lineOffsets([0x0041, 0x000B, 0x0042]), [0, 2, 3])
    }

    /// LB5: CR × LF — CR and LF form one break.
    func testLB5() {
        XCTAssertEqual(lineOffsets([0x000D, 0x000A]), [0, 2])
    }

    /// LB6: no break before ZW (word joiner) or after ZW.
    func testLB6() {
        // ZW (0x200B ZWSP) after a letter: no break before it.
        XCTAssertEqual(lineOffsets([0x0041, 0x200B]), [0, 2])
        // ZWSP before a letter: the break falls after the ZWSP (LB7 keeps
        // the ZWSP with the following text).
        XCTAssertEqual(lineOffsets([0x200B, 0x0041]), [0, 1, 2])
    }

    /// LB7: no break before SP or ZW.
    func testLB7() {
        // No break before a space.
        XCTAssertEqual(lineOffsets([0x0041, 0x0020]), [0, 2])
    }

    /// LB8: ZW SP* ÷ — break after a zero-width space and its spaces.
    func testLB8() {
        // ZWSP (0x200B) followed by a space then a letter: break after
        // the space (LB8 wins over LB7 here).
        XCTAssertEqual(lineOffsets([0x200B, 0x0020, 0x0041]), [0, 2, 3])
    }

    /// LB8a: do not break after a raw ZWJ.
    func testLB8a() {
        // ZWJ (0x200D): no break after it.
        XCTAssertEqual(lineOffsets([0x200D, 0x0041]), [0, 2])
    }

    /// LB9: no break inside a combining sequence (CM/ZWJ inherit the base).
    func testLB9() {
        // Base × Extend (0x0300): no break.
        XCTAssertEqual(lineOffsets([0x0041, 0x0300]), [0, 2])
    }

    /// LB10: a CM/ZWJ at line start (after SP/ZW/BK/CR/LF/NL) resolves to
    /// AL and may break.
    func testLB10() {
        // After a space, a combining mark resolves to AL; the break
        // opportunity is governed by the other rules, but the mark itself
        // does not join the preceding cluster.
        XCTAssertEqual(lineOffsets([0x0041, 0x0020, 0x0300]), [0, 2, 3])
    }

    /// LB11: no break before or after WJ (word joiner).
    func testLB11() {
        // WJ (0x2060): no break around it.
        XCTAssertEqual(lineOffsets([0x0041, 0x2060, 0x0042]), [0, 3])
    }

    /// LB12: no break after GL (non-breaking letter / non-breaking space).
    func testLB12() {
        // GL (0x00A0 NO-BREAK SPACE): no break after it.
        XCTAssertEqual(lineOffsets([0x00A0, 0x0041]), [0, 2])
    }

    /// LB12a: no break before GL except after SP/HY/HH.
    func testLB12a() {
        // GL (0x00A0) after a letter: no break before it.
        XCTAssertEqual(lineOffsets([0x0041, 0x00A0]), [0, 2])
        // GL after a space: a break is allowed before it.
        XCTAssertEqual(lineOffsets([0x0020, 0x00A0]), [0, 1, 2])
    }

    /// LB13: no break before CL, CP, EX, SY.
    func testLB13() {
        // CL (0x007D RIGHT BRACE): no break before it.
        XCTAssertEqual(lineOffsets([0x0041, 0x007D]), [0, 2])
        // EX (0x0021 EXCLAMATION MARK): no break before it.
        XCTAssertEqual(lineOffsets([0x0041, 0x0021]), [0, 2])
    }

    /// LB14: no break after OP (open punctuation) and its SP*.
    func testLB14() {
        // OP (0x0028 LEFT PARENTHESIS): no break after it.
        XCTAssertEqual(lineOffsets([0x0028, 0x0041]), [0, 2])
        // OP SP × letter: no break after the space either (the space
        // stays with the OP).
        XCTAssertEqual(lineOffsets([0x0028, 0x0020, 0x0041]), [0, 3])
    }

    /// LB15a: no break after (special) Pi SP*.
    func testLB15a() {
        // Pi (0x00AB LEFT-POINTING DOUBLE ANGLE QUOTATION MARK): no break
        // after it.
        XCTAssertEqual(lineOffsets([0x00AB, 0x0041]), [0, 2])
    }

    /// LB15b: no break before Pf in the listed contexts.
    func testLB15b() {
        // Pf (0x00BB RIGHT-POINTING DOUBLE ANGLE QUOTATION MARK) at eot:
        // no break before it.
        XCTAssertEqual(lineOffsets([0x0041, 0x00BB]), [0, 2])
    }

    /// LB15c: SP ÷ IS NU — break after a space before a decimal point.
    func testLB15c() {
        // ". 1": IS (0x002C), space, NU — the break is after the space,
        // before the NU (LB15c).
        XCTAssertEqual(lineOffsets([0x002C, 0x0020, 0x0031]), [0, 1, 3])
    }

    /// LB15d: no break before IS (except LB15c).
    func testLB15d() {
        // IS (0x002C) after a letter: no break before it.
        XCTAssertEqual(lineOffsets([0x0041, 0x002C]), [0, 2])
    }

    /// LB16: no break between (CL|CP) SP* and NS.
    func testLB16() {
        // CL (0x007D) SP NS (0x17D6): no break.
        XCTAssertEqual(lineOffsets([0x007D, 0x0020, 0x17D6]), [0, 3])
    }

    /// LB17: no break between B2 SP* and B2.
    func testLB17() {
        // B2 (0x2014 EM DASH): no break between two B2s.
        XCTAssertEqual(lineOffsets([0x2014, 0x2014]), [0, 2])
        // B2 SP B2: no break.
        XCTAssertEqual(lineOffsets([0x2014, 0x0020, 0x2014]), [0, 3])
    }

    /// LB18: break after SP.
    func testLB18() {
        // "a b": break after the space.
        XCTAssertEqual(lineOffsets([0x0041, 0x0020, 0x0042]), [0, 2, 3])
    }

    /// LB19: no break before or after a non-initial unresolved QU.
    func testLB19() {
        // QU (0x0022 QUOTATION MARK) unresolved: no break around it.
        XCTAssertEqual(lineOffsets([0x0041, 0x0022]), [0, 2])
        XCTAssertEqual(lineOffsets([0x0022, 0x0041]), [0, 2])
    }

    /// LB19a: no break either side of an unresolved QU unless surrounded
    /// by East Asian characters.
    func testLB19a() {
        // QU without East Asian neighbors: no break.
        XCTAssertEqual(lineOffsets([0x0041, 0x0022, 0x0042]), [0, 3])
    }

    /// LB20: break before and after unresolved CB.
    func testLB20() {
        // CB (0xFFFC OBJECT REPLACEMENT CHARACTER): break around it.
        XCTAssertEqual(lineOffsets([0x0041, 0xFFFC, 0x0042]), [0, 1, 2, 3])
    }

    /// LB20a: no break after (sot|BK|CR|LF|NL|SP|ZW|CB|GL) (HY|HH) × (AL|HL).
    func testLB20a() {
        // HY (0x002D HYPHEN-MINUS) word-initial: no break after it.
        XCTAssertEqual(lineOffsets([0x002D, 0x0041]), [0, 2])
        // HY after a space: LB20a suppresses the break after the hyphen
        // (the space is in the allowed predecessor list).
        XCTAssertEqual(lineOffsets([0x0020, 0x002D, 0x0041]), [0, 1, 3])
    }

    /// LB21: no break before BA/HH/HY/NS; no break after BB.
    func testLB21() {
        // BA (0x0009 CHARACTER TABULATION): no break before it.
        XCTAssertEqual(lineOffsets([0x0041, 0x0009]), [0, 2])
        // NS (0x17D6): no break before it.
        XCTAssertEqual(lineOffsets([0x0041, 0x17D6]), [0, 2])
        // BB (0x00B4 ACUTE ACCENT): no break after it.
        XCTAssertEqual(lineOffsets([0x00B4, 0x0041]), [0, 2])
    }

    /// LB21a: HL (HY|HH) × [^HL] — no break across a hyphen after HL.
    func testLB21a() {
        // HL (0x05D0 HEBREW LETTER ALEF) HY × non-HL: no break.
        XCTAssertEqual(lineOffsets([0x05D0, 0x002D, 0x0041]), [0, 3])
    }

    /// LB21b: SY × HL — no break between SY and HL.
    func testLB21b() {
        // SY (0x002F SOLIDUS) × HL (0x05D0): no break.
        XCTAssertEqual(lineOffsets([0x002F, 0x05D0]), [0, 2])
    }

    /// LB22: no break before ellipses (IN).
    func testLB22() {
        // IN (0x2026 HORIZONTAL ELLIPSIS): no break before it.
        XCTAssertEqual(lineOffsets([0x0041, 0x2026]), [0, 2])
    }

    /// LB23: no break between (AL|HL) and NU.
    func testLB23() {
        // AL × NU (0x0031): no break.
        XCTAssertEqual(lineOffsets([0x0041, 0x0031]), [0, 2])
        // NU × AL: no break.
        XCTAssertEqual(lineOffsets([0x0031, 0x0041]), [0, 2])
    }

    /// LB23a: PR × (ID|EB|EM); (ID|EB|EM) × PO.
    func testLB23a() {
        // PR (0x0024 DOLLAR SIGN) × ID (0x1B5C): no break.
        XCTAssertEqual(lineOffsets([0x0024, 0x1B5C]), [0, 2])
        // ID (0x1B5C) × PO (0x0025): no break.
        XCTAssertEqual(lineOffsets([0x1B5C, 0x0025]), [0, 2])
    }

    /// LB24: (PR|PO) × (AL|HL); (AL|HL) × (PR|PO).
    func testLB24() {
        // PR (0x0024) × AL (0x0041): no break.
        XCTAssertEqual(lineOffsets([0x0024, 0x0041]), [0, 2])
        // AL (0x0041) × PO (0x0025): no break.
        XCTAssertEqual(lineOffsets([0x0041, 0x0025]), [0, 2])
    }

    /// LB25: numeric rules — no break between digits and their
    /// separators.
    func testLB25() {
        // NU × NU: no break.
        XCTAssertEqual(lineOffsets([0x0031, 0x0032]), [0, 2])
        // HY × NU: no break.
        XCTAssertEqual(lineOffsets([0x002D, 0x0031]), [0, 2])
        // IS × NU: no break.
        XCTAssertEqual(lineOffsets([0x002C, 0x0031]), [0, 2])
    }

    /// LB26: no break within a run of Hangul jamo.
    func testLB26() {
        // JL (0x1100) × JL: no break.
        XCTAssertEqual(lineOffsets([0x1100, 0x1100]), [0, 2])
        // JV (0x1160) × JT (0x11A8): no break.
        XCTAssertEqual(lineOffsets([0x1160, 0x11A8]), [0, 2])
    }

    /// LB27: no break between a jamo and PO, or PR and a jamo.
    func testLB27() {
        // JL (0x1100) × PO (0x0025): no break.
        XCTAssertEqual(lineOffsets([0x1100, 0x0025]), [0, 2])
        // PR (0x0024) × JL (0x1100): no break.
        XCTAssertEqual(lineOffsets([0x0024, 0x1100]), [0, 2])
    }

    /// LB28: no break between AL and AL.
    func testLB28() {
        // AL (0x0041) × AL (0x0042): no break.
        XCTAssertEqual(lineOffsets([0x0041, 0x0042]), [0, 2])
    }

    /// LB28a: no break within a Devanagari-style AK/AS/VF/VI sequence.
    func testLB28a() {
        // AS (0x1B50) × VI (0x1B44): no break.
        XCTAssertEqual(lineOffsets([0x1B50, 0x1B44]), [0, 2])
    }

    /// LB29: no break between IS and AL.
    func testLB29() {
        // IS (0x002C) × AL (0x0041): no break.
        XCTAssertEqual(lineOffsets([0x002C, 0x0041]), [0, 2])
    }

    /// LB30: no break between (AL|HL|NU) and an OP that is not East Asian.
    func testLB30() {
        // AL × OP (0x0028): no break.
        XCTAssertEqual(lineOffsets([0x0041, 0x0028]), [0, 2])
    }

    /// LB30a: no break within a run of RI.
    func testLB30a() {
        // RI (0x1F1E6) × RI: no break within a pair.
        XCTAssertEqual(lineOffsets([0x1F1E6, 0x1F1E7]), [0, 4])
    }

    /// LB30b: no break between EB/Extended_Pictographic and EM.
    func testLB30b() {
        // EB (0x261D) × EM (0x1F3FB): no break.
        XCTAssertEqual(lineOffsets([0x261D, 0x1F3FB]), [0, 3])
    }

    /// LB31: break everywhere else (the default).
    func testLB31() {
        // A letter and a space break (LB18 decides, but LB31 is the
        // default for everything not covered): use a letter followed by
        // a symbol that is not covered by an earlier rule.
        XCTAssertEqual(lineOffsets([0x0041, 0x0025]), [0, 1, 2])
    }
}