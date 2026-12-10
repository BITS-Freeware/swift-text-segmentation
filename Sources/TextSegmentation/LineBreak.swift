// Line breaking — UAX #14, Unicode 18.0.0.
//
// Shared types for the line breaker: property codes, class resolution,
// effective classes, and the scalar-loop driver. The rules themselves are
// split by rule group across the LineBreak rule-group files.

import Foundation

/// Line-break property codes (index into `LineBreak.values`).
enum LB {
    static let ai: UInt8 = 0
    static let ak: UInt8 = 1
    static let al: UInt8 = 2
    static let ap_: UInt8 = 3
    static let as_: UInt8 = 4
    static let b2: UInt8 = 5
    static let ba: UInt8 = 6
    static let bb: UInt8 = 7
    static let bk: UInt8 = 8
    static let cb: UInt8 = 9
    static let cj_: UInt8 = 10
    static let cl: UInt8 = 11
    static let cm: UInt8 = 12
    static let cp: UInt8 = 13
    static let cr: UInt8 = 14
    static let eb: UInt8 = 15
    static let em: UInt8 = 16
    static let ex: UInt8 = 17
    static let gl: UInt8 = 18
    static let h2: UInt8 = 19
    static let h3: UInt8 = 20
    static let hh: UInt8 = 21
    static let hl: UInt8 = 22
    static let hy: UInt8 = 23
    static let id: UInt8 = 24
    static let in_: UInt8 = 25
    static let is_: UInt8 = 26
    static let jl_: UInt8 = 27
    static let jt: UInt8 = 28
    static let jv_: UInt8 = 29
    static let lf: UInt8 = 30
    static let nl: UInt8 = 31
    static let ns: UInt8 = 32
    static let nu: UInt8 = 33
    static let op: UInt8 = 34
    static let po: UInt8 = 35
    static let pr: UInt8 = 36
    static let qu: UInt8 = 37
    static let ri: UInt8 = 38
    static let sa: UInt8 = 39
    static let sg: UInt8 = 40
    static let sp: UInt8 = 41
    static let sy: UInt8 = 42
    static let vf: UInt8 = 43
    static let vi: UInt8 = 44
    static let wj: UInt8 = 45
    static let xx: UInt8 = 46
    static let zw: UInt8 = 47
    static let zwj: UInt8 = 48
}

enum LineBreaker {
    static let hardBreak: Set<UInt8> = [LB.bk, LB.cr, LB.lf, LB.nl]

    private static let pi: Set<UInt32> = [
        0x00AB, 0x2018, 0x201B, 0x201C, 0x201F, 0x2039, 0x2E02, 0x2E04, 0x2E09,
        0x2E0C, 0x2E1C, 0x2E20,
    ]
    private static let pf: Set<UInt32> = [
        0x00BB, 0x2019, 0x201D, 0x203A, 0x2E03, 0x2E05, 0x2E0A, 0x2E0D, 0x2E1D, 0x2E21,
    ]

    static func isPi(_ cp: UInt32) -> Bool { pi.contains(cp) }
    static func isPf(_ cp: UInt32) -> Bool { pf.contains(cp) }

    static func isEastAsianWide(_ cp: UInt32) -> Bool {
        let v = EastAsianWidth.value(cp)
        return v == 1 || v == 2 || v == 5   // F | H | W
    }

    /// Class of the code point, with the SA/CJ->AL/NS, SG->AL, XX->AL, AI->AL(EA) resolution.
    static func baseClass(_ cp: UInt32) -> UInt8 {
        var v = LineBreak.value(cp)
        if v == LB.sa {
            // Only Mn/Mc remain CM; anything else -> AL
            let gc = SAMnMc.value(cp)
            if gc == SAMnMc.values.firstIndex(of: "Mn")! || gc == SAMnMc.values.firstIndex(of: "Mc")! { return LB.cm }
            return LB.al
        }
        if v == LB.sg || v == LB.xx { return LB.al }
        if v == LB.cj_ { return LB.ns }
        if v == LB.ai { return LB.al } // resolved as AL; EA determination done by isEastAsianWide
        return v
    }

    static func isEastAsian(_ cp: UInt32) -> Bool {
        let v = baseClass(cp)
        if v == LB.al { return isEastAsianWide(cp) && LineBreak.value(cp) != LB.ai }
        if v == LB.ai { return true }
        return false
    }

    // Simplified: isAI(cp) means AI-class or AL-EA
    static func isAI(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        if v == LB.ai { return true }
        if v == LB.al && isEastAsianWide(cp) { return true }
        if v == LB.sa && isEastAsianWide(cp) { return true }
        if v == LB.sg && isEastAsianWide(cp) { return true }
        return false
    }

    static func isID(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.id || (v == LB.al && isEastAsianWide(cp))
    }

    static func isAL(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.al || (v == LB.ai && isEastAsianWide(cp)) || v == LB.ai || v == LB.cj_ || v == LB.sg || v == LB.xx
    }

    static func isIN(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.in_ || v == LB.hl
    }

    static func isNU(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.nu }
    static func isPR(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.pr }
    static func isPO(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.po }
    static func isHY(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.hy }
    static func isCL(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.cl }
    static func isBA(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.ba }
    static func isNS(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.ns }
    static func isBB(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.bb }
    static func isIS(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.is_ }
    static func isSY(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.sy }
    static func isOP(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.op }
    static func isGL(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.gl }
    static func isCB(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.cb }
    static func isWJ(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.wj }
    static func isQU(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.qu }
    static func isB2(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.b2 }
    static func isRI(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.ri }
    static func isEB(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.eb }
    static func isEM(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.em }
    static func isINF(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.in_ }

    static func isSafeCn(_ cp: UInt32) -> Bool { Unassigned.value(cp) == 1 }

    static func isJLJV(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.jl_ || v == LB.jv_ || v == LB.h2 || v == LB.h3
    }
    static func isJT(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.jt }

    static func isIDOrAL(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.id || v == LB.al
    }

    static func isEastAsianChar(_ cp: UInt32) -> Bool {
        // $EastAsian = any code point with ea=F|H|W
        return isEastAsianWide(cp)
    }

    // §LB1 resolutions
    // Spec LB9: CM/ZWJ sequences inherit the base char's class except after sot/BK/CR/LF/NL/SP/ZW,
    // where they resolve to AL. LB10: CM/ZWJ at line start (after SP/BK/CR/LF/NL/ZW) -> AL.
    // We precompute the effective class for every position once per string.
    static func computeEffectiveClasses(_ cps: [UInt32]) -> [UInt8] {
        var eff = [UInt8](repeating: LB.xx, count: cps.count)
        for i in 0..<cps.count {
            let raw = baseClass(cps[i])
            if raw != LB.cm && raw != LB.zwj { eff[i] = raw; continue }
            // look back over CM/ZWJ run
            var j = i
            var baseRaw: UInt8 = LB.al
            var found = false
            while j >= 0 {
                let prev = baseClass(cps[j])
                if prev == LB.cm || prev == LB.zwj { j -= 1; continue }
                if hardBreak.contains(prev) || prev == LB.sp || prev == LB.zw { baseRaw = LB.al }
                else { baseRaw = prev }
                found = true
                break
            }
            if !found { baseRaw = LB.al }  // entirely leading CM/ZWJ run → sot → AL
            eff[i] = baseRaw
        }
        // LB10 reinterpretation handled implicitly by the lookback (CM-after-SP → AL).
        return eff
    }

    static func internalBreaks(_ cps: [UInt32]) -> [Int] {
        guard cps.count > 1 else { return [] }
        let eff = computeEffectiveClasses(cps)
        var offsets: [Int] = []
        var utf16 = 0
        for i in 0..<cps.count - 1 {
            utf16 += cps[i] <= 0xFFFF ? 1 : 2
            if allowsBreak(after: i, before: i + 1, cps: cps, eff: eff) {
                offsets.append(utf16)
            }
        }
        return offsets
    }

    /// The kind of the line break at `utf16Offset`: mandatory (a hard
    /// break: BK, CR, LF, NL, or CR LF) or allowed.
    static func breakKind(at utf16Offset: Int, in text: String) -> LineBreakKind {
        let cps = text.unicodeScalars.map { $0.value }
        return isMandatory(atBreak: utf16Offset, cps: cps) ? .mandatory : .allowed
    }

    /// True when the line break whose end is at UTF-16 offset `u` is
    /// mandatory (LB4/LB5: after BK, CR, LF, NL, or a CR LF pair). The
    /// break follows the scalar that ends at `u`.
    static func isMandatory(atBreak u: Int, cps: [UInt32]) -> Bool {
        // Find the scalar immediately before the break: the last scalar
        // whose end offset is `u`.
        var off = 0
        var prevIdx = -1
        for (i, cp) in cps.enumerated() {
            if off == u { break }
            off += cp <= 0xFFFF ? 1 : 2
            if off == u { prevIdx = i }
        }
        guard prevIdx >= 0 else { return false }
        let cls = baseClass(cps[prevIdx])
        if cls == LB.bk || cls == LB.cr || cls == LB.lf || cls == LB.nl { return true }
        // CR LF is one mandatory break at the end of the LF; the CR's own
        // end is not a break (LB5 keeps CR × LF together), so only the LF
        // end counts, already covered by cls == LB.lf above.
        return false
    }

    /// The mandatory line breaks (UTF-16 offsets) of `text`, computed in
    /// one pass with a prefix map from offset to the class of the scalar
    /// before it, so asking for every break's kind is O(n) instead of
    /// O(n²).
    static func breaks(in text: String) -> [LineBreakOpportunity] {
        let cps = text.unicodeScalars.map { $0.value }
        guard !cps.isEmpty else { return [] }
        let inner = internalBreaks(cps)
        guard !inner.isEmpty else { return [] }
        // Prefix map: for each scalar index, the UTF-16 offset just after
        // it; and the class of each scalar.
        var offToPrevClass: [Int: UInt8] = [:]
        offToPrevClass.reserveCapacity(cps.count)
        var off = 0
        for cp in cps {
            off += cp <= 0xFFFF ? 1 : 2
            offToPrevClass[off] = baseClass(cp)
        }
        return inner.map {
            let cls = offToPrevClass[$0]
            let mandatory = cls == LB.bk || cls == LB.cr || cls == LB.lf || cls == LB.nl
            return LineBreakOpportunity(utf16Offset: $0, kind: mandatory ? .mandatory : .allowed)
        }
    }

    /// The LB rules that decide a break between cps[i] and cps[i+1]. Called by
    /// `internalBreaks`; implemented across the rule-group files.
    static func allowsBreak(after i: Int, before j: Int, cps: [UInt32], eff: [UInt8]) -> Bool {
        // LB9: no break inside a combining sequence (base + CM/ZWJ run inherit base class).
        // Exception (LB10): a CM/ZWJ run whose base is SP/ZW/BK/CR/LF/NL or is at line start
        // resolves to AL and may break.
        // The CM/ZWJ must be on the right side (j): the break is between the base and its mark.
        // If the CM is on the left side (i), the break is after the combining sequence.
        if baseClass(cps[j]) == LB.cm || baseClass(cps[j]) == LB.zwj {
            var b = j
            while b >= 0 && (baseClass(cps[b]) == LB.cm || baseClass(cps[b]) == LB.zwj) { b -= 1 }
            if b < 0 {
                // entirely leading CM/ZWJ run → line start → AL, may break
            } else {
                let baseRaw = baseClass(cps[b])
                if !(hardBreak.contains(baseRaw) || baseRaw == LB.sp || baseRaw == LB.zw) {
                    return false
                }
            }
        }

        // Resolved classes for the two gap endpoints
        let w = eff[i]   // class of char at position i (effective)
        let v = eff[j]   // class of char at position j (effective)

        // Rules LB1 to LB31 live in the rule-group files; each group is
        // applied in order and returns true for break, false for no break,
        // or nil when its rules do not match this gap.
        let groups: [(Int, Int, ([UInt32], [UInt8], Int, Int, Int, UInt8, UInt8) -> Bool?)] = [
            (1, 8, lbRulesGroup1),
            (11, 14, lbRulesGroup11),
            (15, 17, lbRulesGroup15),
            (18, 19, lbRulesGroup18),
            (20, 21, lbRulesGroup20),
            (22, 25, lbRulesGroup22),
            (26, 28, lbRulesGroup26),
            (29, 31, lbRulesGroup29),
        ]
        for (_, _, f) in groups {
            if let r = f(cps, eff, i, j, cps.count, w, v) {
                return r
            }
        }
        // LB31: default break.
        return true
    }
}
