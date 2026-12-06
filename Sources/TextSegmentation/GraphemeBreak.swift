// Grapheme cluster boundaries — UAX #29, rules GB1–GB999, Unicode 18.0.0.
//
// We implement the *extended* grapheme clusters (the default, UAX29-C1-1),
// so GB9a, GB9b and GB9c all apply.
//
// The algorithm scans left to right and decides, for each gap between two
// code points, whether a break is allowed. Rules are applied in order; the
// first that matches decides the gap.

import Foundation

/// Grapheme break property codes (index into `GraphemeBreak.values`).
private enum GB {
    static let cr: UInt8 = 0
    static let control: UInt8 = 1
    static let extend: UInt8 = 2
    static let l: UInt8 = 3
    static let lf: UInt8 = 4
    static let lv: UInt8 = 5
    static let lvt: UInt8 = 6
    static let prepend: UInt8 = 8
    static let regionalIndicator: UInt8 = 9
    static let spacingMark: UInt8 = 10
    static let t: UInt8 = 11
    static let v: UInt8 = 12
    static let zwj: UInt8 = 13
}

/// InCB (Indic_Conjunct_Break) codes (index into `IndicConjunctBreak.values`).
private enum InCB {
    static let consonant: UInt8 = 0
    static let extend: UInt8 = 1
    static let linker: UInt8 = 2
}

enum GraphemeBreaker {
    /// Internal break offsets (UTF-16) for `cps`, one decision per gap.
    static func internalBreaks(_ cps: [UInt32]) -> [Int] {
        guard cps.count > 1 else { return [] }
        var offsets: [Int] = []
        var utf16 = 0
        for i in cps.indices {
            utf16 += cps[i] <= 0xFFFF ? 1 : 2
            if i < cps.count - 1 && allowsBreak(before: cps[i + 1], after: cps[i], cps: cps, i: i + 1) {
                offsets.append(utf16)
            }
        }
        return offsets
    }

    /// True if a break is allowed between `cps[i-1]` and `cps[i]`.
    private static func allowsBreak(before cur: UInt32, after prev: UInt32, cps: [UInt32], i: Int) -> Bool {
        let p = GraphemeBreak.value(prev)
        let c = GraphemeBreak.value(cur)

        // GB3: CR × LF
        if p == GB.cr && c == GB.lf { return false }
        // GB4: (Control | CR | LF) ÷
        if p == GB.control || p == GB.cr || p == GB.lf { return true }
        // GB5: ÷ (Control | CR | LF)
        if c == GB.control || c == GB.cr || c == GB.lf { return true }
        // GB6: L × (L | V | LV | LVT)
        if p == GB.l && (c == GB.l || c == GB.v || c == GB.lv || c == GB.lvt) { return false }
        // GB7: (LV | V) × (V | T)
        if (p == GB.lv || p == GB.v) && (c == GB.v || c == GB.t) { return false }
        // GB8: (LVT | T) × T
        if (p == GB.lvt || p == GB.t) && c == GB.t { return false }
        // GB9: × (Extend | ZWJ)
        if c == GB.extend || c == GB.zwj { return false }
        // GB9a: × SpacingMark
        if c == GB.spacingMark { return false }
        // GB9b: Prepend ×
        if p == GB.prepend { return false }
        // GB9c: \p{InCB=Linker} \p{InCB=Extend}* × \p{InCB=Consonant}
        if IndicConjunctBreak.value(cur) == InCB.consonant {
            var k = i - 1
            while k >= 0 && IndicConjunctBreak.value(cps[k]) == InCB.extend { k -= 1 }
            if k >= 0 && IndicConjunctBreak.value(cps[k]) == InCB.linker { return false }
        }
        // GB11: \p{Extended_Pictographic} Extend* ZWJ × \p{Extended_Pictographic}
        if ExtendedPictographic.value(cur) == 1 && p == GB.zwj {
            var k = i - 2
            while k >= 0 && GraphemeBreak.value(cps[k]) == GB.extend { k -= 1 }
            if k >= 0 && ExtendedPictographic.value(cps[k]) == 1 { return false }
        }
        // GB12/GB13: regional indicator pairs.
        if p == GB.regionalIndicator && c == GB.regionalIndicator {
            // Count the run of RIs ending at cps[i-1].
            var run = 0
            var k = i - 1
            while k >= 0 && GraphemeBreak.value(cps[k]) == GB.regionalIndicator {
                run += 1
                k -= 1
            }
            // No break when the run length is odd (the two RIs form a pair).
            if run % 2 == 1 { return false }
        }
        // GB999: break everywhere.
        return true
    }
}
