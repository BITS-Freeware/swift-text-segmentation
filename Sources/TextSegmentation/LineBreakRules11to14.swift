// Line breaking — UAX #14, rules LB11 to LB14, Unicode 18.0.0.

import Foundation

/// Rules LB11 to LB14. Returns the decision when one of these rules matches
/// the gap; nil when none of them does.
func lbRulesGroup11(_ cps: [UInt32], _ eff: [UInt8], _ i: Int, _ j: Int,
                    _ count: Int,
                    _ w: UInt8, _ v: UInt8) -> Bool? {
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
    return nil
}