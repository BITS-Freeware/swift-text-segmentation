// Line breaking — UAX #14, rules LB1 to LB8, Unicode 18.0.0.

import Foundation

/// Rules LB1 to LB8. Returns the decision when one of these rules matches
/// the gap; nil when none of them does.
func lbRulesGroup1(_ cps: [UInt32], _ eff: [UInt8], _ i: Int, _ j: Int,
                   _ count: Int,
                   _ w: UInt8, _ v: UInt8) -> Bool? {
    // LB5: CR × LF — no break between CR and LF (they form one hard break)
    if w == LB.cr && v == LB.lf { return false }
    // LB1: hard-break hard breaks
    if LineBreaker.hardBreak.contains(w) { return true }
    if LineBreaker.hardBreak.contains(v) { return false }
    // LB8a: do not break after a raw ZWJ
    if LineBreaker.baseClass(cps[i]) == LB.zwj { return false }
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
    return nil
}