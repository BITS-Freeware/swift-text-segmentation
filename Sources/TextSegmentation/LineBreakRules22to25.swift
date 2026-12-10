// Line breaking — UAX #14, rules LB22 to LB25, Unicode 18.0.0.

import Foundation

/// Rules LB22 to LB25. Returns the decision when one of these rules matches
/// the gap; nil when none of them does.
func lbRulesGroup22(_ cps: [UInt32], _ eff: [UInt8], _ i: Int, _ j: Int,
                    _ count: Int,
                    _ w: UInt8, _ v: UInt8) -> Bool? {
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
    if w == LB.po && v == LB.op && j + 1 < count && LineBreak.value(cps[j + 1]) == LB.nu { return false }
    if w == LB.po && v == LB.nu { return false }
    if w == LB.pr && v == LB.op && j + 1 < count && LineBreak.value(cps[j + 1]) == LB.nu { return false }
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
    return nil
}