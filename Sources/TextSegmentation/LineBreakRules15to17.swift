// Line breaking — UAX #14, rules LB15 to LB17, Unicode 18.0.0.

import Foundation

/// Rules LB15 to LB17. Returns the decision when one of these rules matches
/// the gap; nil when none of them does.
func lbRulesGroup15(_ cps: [UInt32], _ eff: [UInt8], _ i: Int, _ j: Int,
                    _ count: Int,
                    _ w: UInt8, _ v: UInt8) -> Bool? {
    // LB14 leaves k at the non-SP/CM/ZWJ character before the gap; LB15a
    // reuses it. Recompute it here (LB14 lives in the previous group).
    var k = i
    while k > 0 {
        let raw = LineBreak.value(cps[k])
        if raw == LB.sp || raw == LB.cm || raw == LB.zwj { k -= 1; continue }
        break
    }
    // LB15a: no break after (special) Pi SP* — special immediately precedes Pi
    if LineBreaker.isPi(cps[k]) {
        if k == 0 {
            return false // sot + Pi + SP* ×
        }
        let cls = LineBreak.value(cps[k - 1])
        if cls == LB.bk || cls == LB.cr || cls == LB.lf || cls == LB.nl || cls == LB.op || cls == LB.qu || cls == LB.gl || cls == LB.sp || cls == LB.zw {
            return false
        }
    }
    // LB15b: no break before Pf at end / before SP|GL|WJ|CL|QU|CP|EX|IS|SY|BK|CR|LF|NL|ZW|eot
    if LineBreaker.isPf(cps[j]) {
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
        var k2 = i
        while k2 > 0 && LineBreak.value(cps[k2]) == LB.sp { k2 -= 1 }
        if k2 >= 0 && (eff[k2] == LB.cl || eff[k2] == LB.cp) { return false }
    }
    // LB17: B2 SP* × B2 — no break within a pair of B2s, even with intervening spaces.
    // A CM/ZWJ between them inherits the B2 class (LB9), so skip SP/CM/ZWJ and
    // check the effective class of the base.
    if v == LB.b2 {
        var k3 = i
        while k3 > 0 {
            let raw = LineBreak.value(cps[k3])
            if raw == LB.sp || raw == LB.cm || raw == LB.zwj { k3 -= 1; continue }
            break
        }
        if k3 >= 0 && eff[k3] == LB.b2 { return false }
    }
    return nil
}