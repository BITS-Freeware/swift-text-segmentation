// One test per grapheme cluster rule (UAX #29, GB1 to GB999), named after
// the rule, each showing the rule deciding a break.

import XCTest
import TextSegmentation

final class GraphemeBreakRuleTests: XCTestCase {
    /// GB1: sot ÷ Any — the text starts with a boundary.
    func testGB1() {
        // The boundaries always include 0 (sot).
        XCTAssertEqual(graphemeOffsets([0x0041]), [0, 1])
    }

    /// GB2: Any × eot — the text ends with a boundary.
    func testGB2() {
        XCTAssertEqual(graphemeOffsets([0x0041]), [0, 1])
    }

    /// GB3: CR × LF — no break between CR and LF.
    func testGB3() {
        XCTAssertEqual(graphemeOffsets([0x000D, 0x000A]), [0, 2])
    }

    /// GB4: (Control | CR | LF) ÷ — break after a control, CR, or LF.
    func testGB4() {
        // CR (0x000D) is Control; break after it.
        XCTAssertEqual(graphemeOffsets([0x000D, 0x0041]), [0, 1, 2])
        // LF (0x000A).
        XCTAssertEqual(graphemeOffsets([0x000A, 0x0041]), [0, 1, 2])
        // A control (0x0000).
        XCTAssertEqual(graphemeOffsets([0x0000, 0x0041]), [0, 1, 2])
    }

    /// GB5: ÷ (Control | CR | LF) — break before a control, CR, or LF.
    func testGB5() {
        XCTAssertEqual(graphemeOffsets([0x0041, 0x000A]), [0, 1, 2])
        XCTAssertEqual(graphemeOffsets([0x0041, 0x000D]), [0, 1, 2])
    }

    /// GB6: L × (L | V | LV | LVT) — no break between two L, or L and a
    /// Hangul jamo/syllable of the matching kind.
    func testGB6() {
        // L × L: two Latin letters do not join (GB999 breaks), but the
        // rule shows the no-break pairing for Hangul L.
        // Hangul Jamo L (0x1100) × L (0x1100).
        XCTAssertEqual(graphemeOffsets([0x1100, 0x1100]), [0, 2])
        // L × V (0x1160 is V).
        XCTAssertEqual(graphemeOffsets([0x1100, 0x1160]), [0, 2])
        // L × LV (0xAC00).
        XCTAssertEqual(graphemeOffsets([0x1100, 0xAC00]), [0, 2])
        // L × LVT (0xAC01 is LVT... use a composed LVT).
        XCTAssertEqual(graphemeOffsets([0x1100, 0xAC01]), [0, 2])
    }

    /// GB7: (LV | V) × (V | T) — no break within a Hangul syllable run.
    func testGB7() {
        // V (0x1160) × V (0x1161).
        XCTAssertEqual(graphemeOffsets([0x1160, 0x1161]), [0, 2])
        // LV (0xAC00) × T (0x11A8).
        XCTAssertEqual(graphemeOffsets([0xAC00, 0x11A8]), [0, 2])
        // V × T.
        XCTAssertEqual(graphemeOffsets([0x1160, 0x11A8]), [0, 2])
    }

    /// GB8: (LVT | T) × T — no break between two T.
    func testGB8() {
        // T (0x11A8) × T (0x11A9).
        XCTAssertEqual(graphemeOffsets([0x11A8, 0x11A9]), [0, 2])
    }

    /// GB9: × (Extend | ZWJ) — no break before a combining mark or ZWJ.
    func testGB9() {
        // Base × Extend (0x0300).
        XCTAssertEqual(graphemeOffsets([0x0041, 0x0300]), [0, 2])
        // Base × ZWJ (0x200D).
        XCTAssertEqual(graphemeOffsets([0x0041, 0x200D]), [0, 2])
    }

    /// GB9a: × SpacingMark — no break before a spacing mark.
    func testGB9a() {
        // Base × SpacingMark (0x0903, Devanagari vowel sign).
        XCTAssertEqual(graphemeOffsets([0x0915, 0x0903]), [0, 2])
    }

    /// GB9b: Prepend × — a Prepend does not break from what follows it.
    /// ARABIC END OF AYAH (0x06DD, a Prepend) joins the cluster that
    /// follows it; a lone Prepend is its own cluster by GB999.
    func testGB9b() {
        // Prepend (0x06DD) followed by a base: the Prepend does not break
        // from the base's cluster.
        XCTAssertEqual(graphemeOffsets([0x06DD, 0x0041]), [0, 2])
    }

    /// GB9c: InCB=Linker InCB=Extend* × InCB=Consonant — no break inside
    /// an Indic conjunct.
    func testGB9c() {
        // Consonant (0x0915) Linker (0x094D) Consonant (0x0930) joins.
        XCTAssertEqual(graphemeOffsets([0x0915, 0x094D, 0x0930]), [0, 3])
    }

    /// GB11: Extended_Pictographic Extend* ZWJ × Extended_Pictographic.
    func testGB11() {
        // Person ZWJ Person joins (each emoji is 2 UTF-16 units).
        XCTAssertEqual(graphemeOffsets([0x1F468, 0x200D, 0x1F469]), [0, 5])
    }

    /// GB12/GB13: regional indicator pairs — no break within a pair.
    func testGB12andGB13() {
        // Two RIs form one cluster.
        XCTAssertEqual(graphemeOffsets([0x1F1E6, 0x1F1E7]), [0, 4])
        // Three RIs: the first two pair, the third breaks.
        XCTAssertEqual(graphemeOffsets([0x1F1E6, 0x1F1E7, 0x1F1E8]), [0, 4, 6])
    }

    /// GB999: any other character sequence breaks (the default).
    func testGB999() {
        // Two Latin letters break.
        XCTAssertEqual(graphemeOffsets([0x0041, 0x0042]), [0, 1, 2])
    }
}