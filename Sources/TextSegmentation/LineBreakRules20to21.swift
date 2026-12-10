// Line breaking — UAX #14, rules LB20 to LB21, Unicode 18.0.0.

import Foundation

/// Rules LB20 to LB21. Returns the decision when one of these rules matches
/// the gap; nil when none of them does.
func lbRulesGroup20(_ cps: [UInt32], _ eff: [UInt8], _ i: Int, _ j: Int,
                    _ count: Int,
                    _ w: UInt8, _ v: UInt8) -> Bool? {
    // LB20: break before and after unresolved CB
    if v == LB.cb || w == LB.cb { return true }
    // LB20a: no break after (sot|BK|CR|LF|NL|SP|ZW|CB|GL) (HY|HH) × (AL|HL)
    // A CM/ZWJ that inherited HY/HH from a preceding hyphen counts as the hyphen.
    if (w == LB.hy || w == LB.hh) && (v == LB.al || v == LB.hl) {
        var k = i
        // if w is a CM/ZWJ that inherited HY/HH, step back to the actual hyphen
        if LineBreaker.baseClass(cps[i]) == LB.cm || LineBreaker.baseClass(cps[i]) == LB.zwj {
            while k > 0 && (LineBreaker.baseClass(cps[k - 1]) == LB.cm || LineBreaker.baseClass(cps[k - 1]) == LB.zwj) { k -= 1 }
            if k > 0 && (LineBreaker.baseClass(cps[k - 1]) == LB.hy || LineBreaker.baseClass(cps[k - 1]) == LB.hh) {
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
    if v == LB.hl && w == LB.sy { return false }
    return nil
}