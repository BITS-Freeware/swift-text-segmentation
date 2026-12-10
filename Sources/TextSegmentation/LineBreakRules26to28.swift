// Line breaking — UAX #14, rules LB26 to LB28, Unicode 18.0.0.

import Foundation

/// Rules LB26 to LB28. Returns the decision when one of these rules matches
/// the gap; nil when none of them does.
func lbRulesGroup26(_ cps: [UInt32], _ eff: [UInt8], _ i: Int, _ j: Int,
                    _ count: Int,
                    _ w: UInt8, _ v: UInt8) -> Bool? {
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
        while p >= 0 && (LineBreaker.baseClass(cps[p]) == LB.cm || LineBreaker.baseClass(cps[p]) == LB.zwj) {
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
        while p >= 0 && LineBreaker.baseClass(cps[p]) == LB.cm { p -= 1 }
        if p >= 0 && LineBreaker.baseClass(cps[p]) == LB.vi && leftAKAS(p - 1) { return false }
    }
    // (AK|◌|AS) × (AK|◌|AS) VF
    if leftAKAS(i) && rightAKAS() && j + 1 < cps.count && LineBreak.value(cps[j + 1]) == LB.vf { return false }
    return nil
}