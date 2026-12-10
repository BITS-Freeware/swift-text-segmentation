// Line breaking — UAX #14, Unicode 18.0.0.

import Foundation

enum LineBreaker {
    private enum LB {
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

    private static let hardBreak: Set<UInt8> = [LB.bk, LB.cr, LB.lf, LB.nl]

    private static let pi: Set<UInt32> = [
        0x00AB, 0x2018, 0x201B, 0x201C, 0x201F, 0x2039, 0x2E02, 0x2E04, 0x2E09,
        0x2E0C, 0x2E1C, 0x2E20,
    ]
    private static let pf: Set<UInt32> = [
        0x00BB, 0x2019, 0x201D, 0x203A, 0x2E03, 0x2E05, 0x2E0A, 0x2E0D, 0x2E1D, 0x2E21,
    ]

    private static func isPi(_ cp: UInt32) -> Bool { pi.contains(cp) }
    private static func isPf(_ cp: UInt32) -> Bool { pf.contains(cp) }

    private static func isEastAsianWide(_ cp: UInt32) -> Bool {
        let v = EastAsianWidth.value(cp)
        return v == 1 || v == 2 || v == 5   // F | H | W
    }

    /// Class of the code point, with the SA/CJ->AL/NS, SG->AL, XX->AL, AI->AL(EA) resolution.
    private static func baseClass(_ cp: UInt32) -> UInt8 {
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

    private static func isEastAsian(_ cp: UInt32) -> Bool {
        let v = baseClass(cp)
        if v == LB.al { return isEastAsianWide(cp) && LineBreak.value(cp) != LB.ai }
        if v == LB.ai { return true }
        return false
    }

    // Simplified: isAI(cp) means AI-class or AL-EA
    private static func isAI(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        if v == LB.ai { return true }
        if v == LB.al && isEastAsianWide(cp) { return true }
        if v == LB.sa && isEastAsianWide(cp) { return true }
        if v == LB.sg && isEastAsianWide(cp) { return true }
        return false
    }

    private static func isID(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.id || (v == LB.al && isEastAsianWide(cp))
    }

    private static func isAL(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.al || (v == LB.ai && isEastAsianWide(cp)) || v == LB.ai || v == LB.cj_ || v == LB.sg || v == LB.xx
    }

    private static func isIN(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.in_ || v == LB.hl
    }

    private static func isNU(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.nu }
    private static func isPR(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.pr }
    private static func isPO(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.po }
    private static func isHY(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.hy }
    private static func isCL(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.cl }
    private static func isBA(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.ba }
    private static func isNS(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.ns }
    private static func isBB(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.bb }
    private static func isIS(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.is_ }
    private static func isSY(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.sy }
    private static func isOP(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.op }
    private static func isGL(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.gl }
    private static func isCB(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.cb }
    private static func isWJ(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.wj }
    private static func isQU(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.qu }
    private static func isB2(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.b2 }
    private static func isRI(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.ri }
    private static func isEB(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.eb }
    private static func isEM(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.em }
    private static func isINF(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.in_ }

    private static func isSafeCn(_ cp: UInt32) -> Bool { Unassigned.value(cp) == 1 }

    private static func isJLJV(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.jl_ || v == LB.jv_ || v == LB.h2 || v == LB.h3
    }
    private static func isJT(_ cp: UInt32) -> Bool { LineBreak.value(cp) == LB.jt }

    private static func isIDOrAL(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.id || v == LB.al
    }

    private static func isEastAsianChar(_ cp: UInt32) -> Bool {
        // $EastAsian = any code point with ea=F|H|W
        return isEastAsianWide(cp)
    }

    // §LB1 resolutions
    // Spec LB9: CM/ZWJ sequences inherit the base char's class except after sot/BK/CR/LF/NL/SP/ZW,
    // where they resolve to AL. LB10: CM/ZWJ at line start (after SP/BK/CR/LF/NL/ZW) -> AL.
    // We precompute the effective class for every position once per string.
    private static func computeEffectiveClasses(_ cps: [UInt32]) -> [UInt8] {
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

    private static func allowsBreak(after i: Int, before j: Int, cps: [UInt32], eff: [UInt8]) -> Bool {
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
        let prevRaw = w
        let nextRaw = v

        // LB5: CR × LF — no break between CR and LF (they form one hard break)
        if w == LB.cr && v == LB.lf { return false }
        // LB1: hard-break hard breaks
        if hardBreak.contains(w) { return true }
        if hardBreak.contains(v) { return false }
        // LB8a: do not break after a raw ZWJ
        if baseClass(cps[i]) == LB.zwj { return false }
        // LB7
        if v == LB.sp || v == LB.zw { return false }
        // LB8: break before any character following a zero-width space,
        // even if one or more spaces intervene.  ZW SP* ÷
        // The break is at the gap after the spaces, before the following char.
        if v != LB.sp && v != LB.zw {
            var k = j - 1
            while k >= 0 && LineBreak.value(cps[k]) == LB.sp { k -= 1 }
            if k >= 0 && LineBreak.value(cps[k]) == LB.zw {
                return true
            }
        }
        // LB11
        if w == LB.wj || v == LB.wj { return false }
        // LB12: no break after GL
        if w == LB.gl { return false }
        // LB12a: no break before GL except after SP/HY/HH
        if v == LB.gl && w != LB.sp && w != LB.hy && w != LB.hh { return false }
        // LB13: no break before CL, CP, EX, SY (IS is handled by LB15c/LB15d)
        if v == LB.cl || v == LB.cp || v == LB.ex || v == LB.sy { return false }
        // LB14 OP SP* × (before next, regardless of next)
        var k = i
        while k > 0 {
            let raw = LineBreak.value(cps[k])
            if raw == LB.sp || raw == LB.cm || raw == LB.zwj { k -= 1; continue }
            break
        }
        if k >= 0 && LineBreak.value(cps[k]) == LB.op { return false }
        // LB15a: no break after (special) Pi SP* — special immediately precedes Pi
        if isPi(cps[k]) {
            if k == 0 {
                return false // sot + Pi + SP* ×
            }
            let cls = LineBreak.value(cps[k - 1])
            if cls == LB.bk || cls == LB.cr || cls == LB.lf || cls == LB.nl || cls == LB.op || cls == LB.qu || cls == LB.gl || cls == LB.sp || cls == LB.zw {
                return false
            }
        }
        // LB15b: no break before Pf at end / before SP|GL|WJ|CL|QU|CP|EX|IS|SY|BK|CR|LF|NL|ZW|eot
        if isPf(cps[j]) {
            // look at next char after j
            let afterClass = j + 1 < cps.count ? eff[j + 1] : nil
            if afterClass == nil { return false } // eot
            if afterClass == LB.sp || afterClass == LB.gl || afterClass == LB.wj || afterClass == LB.cl || afterClass == LB.qu || afterClass == LB.cp || afterClass == LB.ex || afterClass == LB.is_ || afterClass == LB.sy || afterClass == LB.bk || afterClass == LB.cr || afterClass == LB.lf || afterClass == LB.nl || afterClass == LB.zw {
                return false
            }
        }
        // LB15c: SP ÷ IS NU  (break after space before decimal point)
        if w == LB.sp && v == LB.is_ && j + 1 < cps.count && LineBreak.value(cps[j + 1]) == LB.nu { return true }
        // LB15d: no break before IS (except LB15c SP ÷ IS NU above)
        if v == LB.is_ { return false }
        // LB16: (CL|CP) SP* × NS
        if v == LB.ns {
            var k = i
            while k > 0 && LineBreak.value(cps[k]) == LB.sp { k -= 1 }
            if k >= 0 && (eff[k] == LB.cl || eff[k] == LB.cp) { return false }
        }
        // LB17: B2 SP* × B2 — no break within a pair of B2s, even with intervening spaces.
        // A CM/ZWJ between them inherits the B2 class (LB9), so skip SP/CM/ZWJ and
        // check the effective class of the base.
        if v == LB.b2 {
            var k = i
            while k > 0 {
                let raw = LineBreak.value(cps[k])
                if raw == LB.sp || raw == LB.cm || raw == LB.zwj { k -= 1; continue }
                break
            }
            if k >= 0 && eff[k] == LB.b2 { return false }
        }
        // LB18: break after SP
        if w == LB.sp { return true }
        // LB19: no break before non-initial unresolved QU (× [QU-Pi]),
        // nor after non-final unresolved QU ([QU-Pf] ×).
        // In the conformance test all QU marks are unresolved.
        if v == LB.qu && !isPi(cps[j]) { return false }  // × [QU - Pi]
        if w == LB.qu && !isPf(cps[i]) { return false }  // [QU - Pf] ×
        // LB19a: unless surrounded by East Asian characters, no break either
        // side of any unresolved QU mark.
        if v == LB.qu && !isEastAsianChar(cps[i]) { return false }  // [^$EastAsian] × QU
        if v == LB.qu && (j + 1 >= cps.count || !isEastAsianChar(cps[j + 1])) { return false }  // × QU ([^$EastAsian]|eot)
        if w == LB.qu && !isEastAsianChar(cps[j]) { return false }  // QU × [^$EastAsian]
        if w == LB.qu && (i == 0 || !isEastAsianChar(cps[i - 1])) { return false }  // (sot|[^$EastAsian]) QU ×
        // LB20: break before and after unresolved CB
        if v == LB.cb || w == LB.cb { return true }
        // LB20a: no break after (sot|BK|CR|LF|NL|SP|ZW|CB|GL) (HY|HH) × (AL|HL)
        // A CM/ZWJ that inherited HY/HH from a preceding hyphen counts as the hyphen.
        if (w == LB.hy || w == LB.hh) && (v == LB.al || v == LB.hl) {
            var k = i
            // if w is a CM/ZWJ that inherited HY/HH, step back to the actual hyphen
            if baseClass(cps[i]) == LB.cm || baseClass(cps[i]) == LB.zwj {
                while k > 0 && (baseClass(cps[k - 1]) == LB.cm || baseClass(cps[k - 1]) == LB.zwj) { k -= 1 }
                if k > 0 && (baseClass(cps[k - 1]) == LB.hy || baseClass(cps[k - 1]) == LB.hh) {
                    k -= 1
                }
            }
            // k is the hyphen position; check the immediate predecessor
            k -= 1
            if k < 0 {
                return false // word-initial (sot) hyphen
            }
            let cls = LineBreak.value(cps[k])
            if cls == LB.cb || cls == LB.gl || cls == LB.sp || cls == LB.zw
                || cls == LB.bk || cls == LB.cr || cls == LB.lf || cls == LB.nl {
                return false
            }
        }
        // LB21: no break before BA/HH/HY/NS/BB; after acute accents
        if v == LB.ba || v == LB.hh || v == LB.hy || v == LB.ns { return false }
        // BB × (no break after BB)
        if w == LB.bb { return false }
        // LB21a: HL (HY|HH) × [^HL] — w is HY|HH, preceded by HL, break across is suppressed
        if (w == LB.hy || w == LB.hh) && i > 0 && eff[i - 1] == LB.hl {
            if v != LB.hl { return false }
        }
        // LB21b: SY × HL
        if nextRaw == LB.hl && w == LB.sy { return false }
        // LB22: no break before ellipses
        if v == LB.in_ { return false }
        // LB23: no break between (AL|HL) and NU
        if ((eff[i] == LB.al) || w == LB.hl && eff[i] != LB.al) && v == LB.nu { return false }
        if w == LB.nu && ((eff[j] == LB.al) || v == LB.hl) { return false }
        // LB23a: PR × (ID|EB|EM); (ID|EB|EM) × PO
        if (w == LB.pr) && ((eff[j] == LB.id) || v == LB.eb || v == LB.em) { return false }
        if ((eff[i] == LB.id) || w == LB.eb || w == LB.em) && v == LB.po { return false }
        // LB24: (PR|PO) × (AL|HL); (AL|HL) × (PR|PO)
        if (w == LB.pr || w == LB.po) && ((eff[j] == LB.al) || v == LB.hl) { return false }
        if ((eff[i] == LB.al) || w == LB.hl) && (v == LB.pr || v == LB.po) { return false }
        // LB25 numeric rules
        // The spec applies these to the resolved (effective) classes: a CM/ZWJ
        // inherits its base char's class (LB9), so a combining mark after a NU
        // counts as NU here.
        if w == LB.nu && v == LB.nu { return false }
        if w == LB.hy && v == LB.nu { return false }
        if w == LB.is_ && v == LB.nu { return false }
        if w == LB.po && v == LB.op && j + 1 < cps.count && LineBreak.value(cps[j + 1]) == LB.nu { return false }
        if w == LB.po && v == LB.nu { return false }
        if w == LB.pr && v == LB.op && j + 1 < cps.count && LineBreak.value(cps[j + 1]) == LB.nu { return false }
        if w == LB.pr && v == LB.nu { return false }
        // LB25: NU (SY|IS)* CL × PO ; NU (SY|IS)* CP × PO ; NU (SY|IS)* CL × PR ; NU (SY|IS)* CP × PR ; NU (SY|IS)* × PO ; NU (SY|IS)* × PR
        // The lead character of the numeric run: a NU followed by only SY/IS, then the wp position
        func runHasNuBefore(_ pos: Int) -> Bool {
            var k = pos - 1
            var sawNu = false
            while k >= 0 {
                let r = LineBreak.value(cps[k])
                if r == LB.nu { sawNu = true; k -= 1; continue }
                if r == LB.sy || r == LB.is_ { k -= 1; continue }
                return sawNu
            }
            return sawNu
        }
        let wIsNuOrLed = (w == LB.nu) || ((w == LB.sy || w == LB.is_) && runHasNuBefore(i))
        let wIsClCp = (w == LB.cl || w == LB.cp) && runHasNuBefore(i)
        if wIsClCp && (v == LB.po || v == LB.pr) { return false }
        if wIsNuOrLed && (v == LB.po || v == LB.pr) { return false }
        // LB25: NU (SY|IS)* × NU
        if wIsNuOrLed && v == LB.nu { return false }
        // LB26: JL × (JL|JV|H2|H3); (JV|H2) × (JV|JT); (JT|H3) × JT
        let wJL = eff[i] == LB.jl_, wJV = eff[i] == LB.jv_, wH2 = eff[i] == LB.h2
        let wH3 = eff[i] == LB.h3, wJT = eff[i] == LB.jt
        let vJL = eff[j] == LB.jl_, vJV = eff[j] == LB.jv_, vH2 = eff[j] == LB.h2
        let vH3 = eff[j] == LB.h3, vJT = eff[j] == LB.jt
        if wJL && (vJL || vJV || vH2 || vH3) { return false }
        if (wJV || wH2) && (vJV || vJT) { return false }
        if (wJT || wH3) && vJT { return false }
        // LB27: (JL|JV|JT|H2|H3) × PO ; PR × (JL|JV|JT|H2|H3)
        if ((eff[i] == LB.jl_ || eff[i] == LB.jv_ || eff[i] == LB.h2 || eff[i] == LB.h3) || (eff[i] == LB.jt)) && v == LB.po { return false }
        if w == LB.pr && ((eff[j] == LB.jl_ || eff[j] == LB.jv_ || eff[j] == LB.h2 || eff[j] == LB.h3) || (eff[j] == LB.jt)) { return false }
        // LB28: AL × AL
        let wEff2 = eff[i]
        let vEff2 = eff[j]
        if (wEff2 == LB.al || wEff2 == LB.hl) && (vEff2 == LB.al || vEff2 == LB.hl) { return false }
        // LB28a: AP × (AK|◌|AS) ; (AK|◌|AS) × (VF|VI) ; (AK|◌|AS) VI × (AK|◌) ; (AK|◌|AS) × (AK|◌|AS) VF
        let isDotted = (cps[j] == 0x25CC)
        func leftAKAS(_ pos: Int) -> Bool {
            // Look back past CM/ZWJ to find the base character
            var p = pos
            while p >= 0 && (baseClass(cps[p]) == LB.cm || baseClass(cps[p]) == LB.zwj) {
                p -= 1
            }
            if p < 0 { return false }
            let cp = cps[p]
            if cp == 0x25CC { return true }
            let cl = eff[p]
            return cl == LB.ak || cl == LB.as_
        }
        func rightAKAS() -> Bool {
            return (v == LB.ak || v == LB.as_) || isDotted
        }
        // AP × (AK|◌|AS)
        if w == LB.ap_ && rightAKAS() { return false }
        // (AK|◌|AS) × (VF|VI)
        if leftAKAS(i) && (v == LB.vf || v == LB.vi) { return false }
        // (AK|◌|AS) VI CM* × (AK|◌)  (9.1 restatement: CM* inserted)
        if v == LB.ak || isDotted {
            // Walk back from i past CM* to find the VI
            var p = i
            while p >= 0 && baseClass(cps[p]) == LB.cm { p -= 1 }
            if p >= 0 && baseClass(cps[p]) == LB.vi && leftAKAS(p - 1) { return false }
        }
        // (AK|◌|AS) × (AK|◌|AS) VF
        if leftAKAS(i) && rightAKAS() && j + 1 < cps.count && LineBreak.value(cps[j + 1]) == LB.vf { return false }
        // LB29: IS × AL
        if w == LB.is_ && ((eff[j] == LB.al) || v == LB.hl) { return false }
        // LB30: (AL|HL|NU) × [OP-$EastAsian] ; [CP-$EastAsian] × (AL|HL|NU)
        if ((eff[i] == LB.al) || w == LB.hl && eff[i] != LB.al || w == LB.nu) && !isEastAsianChar(cps[j]) && v == LB.op { return false }
        if !isEastAsianChar(cps[i]) && w == LB.cp && ((eff[j] == LB.al) || v == LB.hl || v == LB.nu) { return false }
        // LB30a: sot (RI RI)* RI × RI ; [^RI] (RI RI)* RI × RI
        // Count actual RI characters, walking back past CM/ZWJ (which inherit RI via LB9).
        if w == LB.ri && v == LB.ri {
            var riCount = 0
            var k2 = i
            while k2 >= 0 {
                let raw = baseClass(cps[k2])
                if raw == LB.ri { riCount += 1 }
                else if raw == LB.cm || raw == LB.zwj { k2 -= 1; continue }
                else { break }
                k2 -= 1
            }
            if riCount % 2 == 1 { return false }
        }
        // LB30b: EB × EM ; [Extended_Pictographic & Cn] × EM
        if (w == LB.eb) && v == LB.em { return false }
        // Look back past CM/ZWJ to find the base character
        var p30b = i
        while p30b >= 0 && (baseClass(cps[p30b]) == LB.cm || baseClass(cps[p30b]) == LB.zwj) {
            p30b -= 1
        }
        if p30b >= 0 && ExtendedPictographic.value(cps[p30b]) == 1 && isSafeCn(cps[p30b]) && v == LB.em { return false }
        // LB31: default break
        return true
    }
}
