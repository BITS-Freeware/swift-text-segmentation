// Line breaking — UAX #14, rules LB29 to LB31, Unicode 18.0.0.

import Foundation

/// Rules LB29 to LB31. Returns the decision when one of these rules matches
/// the gap; nil when none of them does. LB31 (break everywhere else) is the
/// caller's default, so this file never returns true.
func lbRulesGroup29(_ cps: [UInt32], _ eff: [UInt8], _ i: Int, _ j: Int,
                    _ count: Int,
                    _ w: UInt8, _ v: UInt8) -> Bool? {
    // LB29: IS × AL
    if w == LB.is_ && ((eff[j] == LB.al) || v == LB.hl) { return false }
    // LB30: (AL|HL|NU) × [OP-$EastAsian] ; [CP-$EastAsian] × (AL|HL|NU)
    if ((eff[i] == LB.al) || w == LB.hl && eff[i] != LB.al || w == LB.nu) && !LineBreaker.isEastAsianChar(cps[j]) && v == LB.op { return false }
    if !LineBreaker.isEastAsianChar(cps[i]) && w == LB.cp && ((eff[j] == LB.al) || v == LB.hl || v == LB.nu) { return false }
    // LB30a: sot (RI RI)* RI × RI ; [^RI] (RI RI)* RI × RI
    // Count actual RI characters, walking back past CM/ZWJ (which inherit RI via LB9).
    if w == LB.ri && v == LB.ri {
        var riCount = 0
        var k2 = i
        while k2 >= 0 {
            let raw = LineBreaker.baseClass(cps[k2])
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
    while p30b >= 0 && (LineBreaker.baseClass(cps[p30b]) == LB.cm || LineBreaker.baseClass(cps[p30b]) == LB.zwj) {
        p30b -= 1
    }
    if p30b >= 0 && ExtendedPictographic.value(cps[p30b]) == 1 && LineBreaker.isSafeCn(cps[p30b]) && v == LB.em { return false }
    return nil
}