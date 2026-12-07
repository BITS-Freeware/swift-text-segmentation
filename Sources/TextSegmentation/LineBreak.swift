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
    private static let noBreakBefore: Set<UInt8> = [LB.bk, LB.cr, LB.lf, LB.nl, LB.sp, LB.zw]

    // QU sub-tags: Pi opens (no break after before... actually Pi: break before), Pf closes (break after)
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
        // A=0,F=1,H=2,N=3,Na=4,W=5
        return v == 1 || v == 5
    }

    private static func isID(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.id || (v == LB.al && isEastAsianWide(cp))
    }
    private static func isAI(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.ai || (v == LB.al && isEastAsianWide(cp))
    }

    private static func isIN(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.in_ || v == LB.hl
    }
    private static func isNU(_ cp: UInt32) -> Bool {
        return LineBreak.value(cp) == LB.nu
    }
    private static func isPR(_ cp: UInt32) -> Bool {
        return LineBreak.value(cp) == LB.pr
    }
    private static func isPO(_ cp: UInt32) -> Bool {
        return LineBreak.value(cp) == LB.po
    }
    private static func isHY(_ cp: UInt32) -> Bool {
        return LineBreak.value(cp) == LB.hy
    }
    private static func isCL(_ cp: UInt32) -> Bool {
        return LineBreak.value(cp) == LB.cl
    }
    private static func isBB(_ cp: UInt32) -> Bool {
        return LineBreak.value(cp) == LB.bb
    }
    private static func isNS(_ cp: UInt32) -> Bool {
        return LineBreak.value(cp) == LB.ns
    }
    private static func isBA(_ cp: UInt32) -> Bool {
        return LineBreak.value(cp) == LB.ba
    }
    private static func isAL(_ cp: UInt32) -> Bool {
        return LineBreak.value(cp) == LB.al
    }
    private static func isIS(_ cp: UInt32) -> Bool {
        return LineBreak.value(cp) == LB.is_
    }
    private static func isSY(_ cp: UInt32) -> Bool {
        return LineBreak.value(cp) == LB.sy
    }
    private static func isOP(_ cp: UInt32) -> Bool {
        return LineBreak.value(cp) == LB.op
    }
    private static func isBBplain(_ cp: UInt32) -> Bool {
        return LineBreak.value(cp) == LB.bb
    }
    private static func isJLJV(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.jl_ || v == LB.jv_ || v == LB.h2 || v == LB.h3
    }
    private static func isJT(_ cp: UInt32) -> Bool {
        return LineBreak.value(cp) == LB.jt
    }

    private static func isIDOrAL(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.id || v == LB.al
    }
    private static func isOPOrHY(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.op || v == LB.hy
    }
    private static func isNUOrSYOrIS(_ cp: UInt32) -> Bool {
        let v = LineBreak.value(cp)
        return v == LB.nu || v == LB.sy || v == LB.is_
    }

    /// Look back skipping SPs. Returns index of nearest non-space cps entry (or -1).
    private static func prevSig(cps: [UInt32], i: Int) -> Int {
        var j = i
        while j > 0 && LineBreak.value(cps[j]) == LB.sp { j -= 1 }
        return j
    }


    static func internalBreaks(_ cps: [UInt32]) -> [Int] {
        guard cps.count > 1 else { return [] }
        var offsets: [Int] = []
        var utf16 = 0
        for i in 0..<cps.count {
            utf16 += cps[i] <= 0xFFFF ? 1 : 2
            if i >= cps.count - 1 { continue }
            if allowsBreak(before: cps[i + 1], after: cps[i], cps: cps, i: i) {
                offsets.append(utf16)
            }
        }
        return offsets
    }

    private static func allowsBreak(before next: UInt32, after prev: UInt32, cps: [UInt32], i: Int) -> Bool {
        let v = LineBreak.value(next)
        let w = LineBreak.value(prev)

        // LB4/LB5: mandatory break after hard line breaks (BK, CR, LF, NL)
        if hardBreak.contains(w) { return true }
        // LB6: no break before hard line breaks
        if hardBreak.contains(v) { return false }
        // LB7: no break before SP or ZW
        if v == LB.sp || v == LB.zw { return false }
        // LB8: break after ZW
        if w == LB.zw { return true }
        // LB9: no break before CM (combining marks)
        if v == LB.cm { return false }
        // LB10: no break before ZWJ
        if v == LB.zwj { return false }
        // LB11: no break before or after WJ
        if w == LB.wj || v == LB.wj { return false }
        // LB12: no break before or after GL
        if w == LB.gl && w != LB.sp { return false }
        if v == LB.gl && w != LB.sp { return false }
        // LB13: no break before CL/EX/IS/SY
        if v == LB.cl || v == LB.ex || v == LB.is_ || v == LB.sy { return false }
        // LB3: no break between two East Asian characters (or CM in East Asian sequence)
        if isAI(prev) && isAI(next) { return false }
        // LB3 with combining marks in East Asian context
        // LB14: no break after OP SP* — OP SP* ×
        if v == LB.op || (w == LB.op && !isPi(prev)) { /* LB14 only applies to OP/letter-number context; see final return */ }
        // no break between OP-SP* and next (regardless of next)
        // i.e. if nearest significant prev is OP, no break before any next
        var j = i
        while j >= 0 && LineBreak.value(cps[j]) == LB.sp { j -= 1 }
        if j >= 0 && LineBreak.value(cps[j]) == LB.op { return false }
        // LB15: QU SP* × OP — no break between QU and OP, even with intervening spaces
        // (approximate: check if prev (or nearest significant prev) is QU and next is OP)
        if (v == LB.op) {
            // walk back skipping SPs
            var j = i
            while j > 0 && LineBreak.value(cps[j]) == LB.sp { j -= 1 }
            if j < i && LineBreak.value(cps[j]) == LB.qu { return false }
        }
        // LB16: CL SP* × NS — no break between CL and NS, even with intervening spaces
        if v == LB.ns {
            var j = i
            while j > 0 && LineBreak.value(cps[j]) == LB.sp { j -= 1 }
            if j < i && LineBreak.value(cps[j]) == LB.cl { return false }
        }
        // LB17: B2 SP* × B2 — no break within em-dashes
        if w == LB.b2 && v == LB.b2 { return false }
        if w == LB.b2 && i > 0 {
            var j = i
            while j > 0 && LineBreak.value(cps[j]) == LB.sp { j -= 1 }
            if j < i && LineBreak.value(cps[j]) == LB.b2 { return false }
        }
        // LB18: break after SP
        if w == LB.sp { return true }
        // LB20-23 mantained defaults: break between QU and AL etc. (LB15a/b handled by CL/QU checks above)
        // QU: break after Pf, break before Pi
        if w == LB.qu && isPf(prev) { return true }
        if v == LB.qu && isPi(next) { return true }
        // default: no break within QU
        if w == LB.qu && v == LB.qu { return false }
        // LB19: no break after Pi / break after Pf — handled above via isPi/isPf
        // LB20: break before CB — default (always break before CB); handled by generic default
        // LB21: no break before BA/HY/NS/BB; after acute accents
        if v == LB.ba || v == LB.hy || v == LB.ns || v == LB.bb { return false }
        if w == LB.ns && v == LB.ns { return false }  // same as AL × IN handled below
        // LB22: do not break between two ellipses or between letters/numbers and ellipsis
        if w == LB.in_ && v == LB.in_ { return false }
        if (isIDOrAL(prev) && v == LB.in_) || (v == LB.in_ && isIDOrAL(next)) { return false }
        // LB23: no break within a9/3a/H%
        if (isID(prev) && isNU(next)) || (isNU(prev) && isID(next)) { return false }
        // LB24: no break between prefix and letter (PR/PO × ID/AL)
        if (w == LB.pr || w == LB.po) && (isID(next) || isAL(next)) { return false }
        // LB25: no break between CL/PR/NU/PO/OP/HY and PO/PR/OP/NU — narrowly the specific class pairs
        let wIsCLOrPROrPOOrOPOrHYOrIS = w == LB.cl || w == LB.pr || w == LB.po || w == LB.op || w == LB.hy || w == LB.is_
        let vIsPOOrPROrOPOrNUOrSY = v == LB.po || v == LB.pr || v == LB.op || v == LB.nu || v == LB.sy
        if wIsCLOrPROrPOOrOPOrHYOrIS && vIsPOOrPROrOPOrNUOrSY {
            // LB25 has specific pairs; keep them all no-break
            if w == LB.cl && (v == LB.po || v == LB.pr) { return false }
            if w == LB.nu && (v == LB.po || v == LB.pr) { return false }
            if w == LB.po && (v == LB.op || v == LB.nu) { return false }
            if w == LB.pr && (v == LB.op || v == LB.nu) { return false }
            if w == LB.hy && v == LB.nu { return false }
            if w == LB.is_ && v == LB.nu { return false }
            if w == LB.nu && v == LB.nu { return false }
            if w == LB.sy && v == LB.nu { return false }
            if w == LB.cl && v == LB.po { return false }
            if w == LB.cl && v == LB.pr { return false }
            if w == LB.nu && v == LB.pr { return false }
            if w == LB.pr && v == LB.op { return false }
            if w == LB.pr && v == LB.nu { return false }
            if w == LB.hy && v == LB.nu { return false }
        }
        // LB26: do not break inside Korean syllable
        let jlLike = isJLJV(prev), jlLikeAfter = isJLJV(next)
        if jlLike && (v == LB.jl_ || v == LB.jv_ || v == LB.h2 || v == LB.h3) { return false }
        if isJT(next) && (jlLike || w == LB.jt || w == LB.h3) { return false }
        // LB27: Korean syllable treated as ID — already covered above via isJT/isJLJV logic
        // LB28: do not break between alphabetics
        if w == LB.al && v == LB.al { return false }
        // LB29: do not break between numeric punctuation and alphabetics
        if w == LB.is_ && v == LB.al { return false }
        // LB30: do not break between letters/numbers/ordinary symbols and OP/CL
        if (isAL(prev) || isNU(prev) || isID(prev)) && v == LB.op { return false }
        if w == LB.cl && (isAL(next) || isNU(next)) { return false }
        // LB31: break everywhere else — default true falls through
        return true
    }

    private static func prevIsSpace(cps: [UInt32], i: Int) -> Bool {
        return LineBreak.value(cps[i]) == LB.sp
    }
}
