// Line breaking — UAX #14, rules LB18 to LB19, Unicode 18.0.0.

import Foundation

/// Rules LB18 to LB19. Returns the decision when one of these rules matches
/// the gap; nil when none of them does.
func lbRulesGroup18(_ cps: [UInt32], _ eff: [UInt8], _ i: Int, _ j: Int,
                    _ count: Int,
                    _ w: UInt8, _ v: UInt8) -> Bool? {
    // LB18: break after SP
    if w == LB.sp { return true }
    // LB19: no break before non-initial unresolved QU (× [QU-Pi]),
    // nor after non-final unresolved QU ([QU-Pf] ×).
    // In the conformance test all QU marks are unresolved.
    if v == LB.qu && !LineBreaker.isPi(cps[j]) { return false }  // × [QU - Pi]
    if w == LB.qu && !LineBreaker.isPf(cps[i]) { return false }  // [QU - Pf] ×
    // LB19a: unless surrounded by East Asian characters, no break either
    // side of any unresolved QU mark.
    if v == LB.qu && !LineBreaker.isEastAsianChar(cps[i]) { return false }  // [^$EastAsian] × QU
    if v == LB.qu && (j + 1 >= cps.count || !LineBreaker.isEastAsianChar(cps[j + 1])) { return false }  // × QU ([^$EastAsian]|eot)
    if w == LB.qu && !LineBreaker.isEastAsianChar(cps[j]) { return false }  // QU × [^$EastAsian]
    if w == LB.qu && (i == 0 || !LineBreaker.isEastAsianChar(cps[i - 1])) { return false }  // (sot|[^$EastAsian]) QU ×
    return nil
}