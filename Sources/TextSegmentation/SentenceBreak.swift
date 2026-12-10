// Sentence boundaries — UAX #29, rules SB1–SB998, Unicode 18.0.0.

import Foundation

private enum SB {
    static let aTerm: UInt8 = 0
    static let cr: UInt8 = 1
    static let close: UInt8 = 2
    static let extend: UInt8 = 3
    static let format: UInt8 = 4
    static let lf: UInt8 = 5
    static let lower: UInt8 = 6
    static let numeric: UInt8 = 7
    static let oLetter: UInt8 = 8
    static let other: UInt8 = 9
    static let sContinue: UInt8 = 10
    static let sTerm: UInt8 = 11
    static let sep: UInt8 = 12
    static let sp: UInt8 = 13
    static let upper: UInt8 = 14
}

enum SentenceBreaker {
    private static func isIgnore(_ v: UInt8) -> Bool { v == SB.extend || v == SB.format }
    private static func isParaSep(_ v: UInt8) -> Bool { v == SB.sep || v == SB.cr || v == SB.lf }
    private static func isSATerm(_ v: UInt8) -> Bool { v == SB.sTerm || v == SB.aTerm }

    /// Returns the sequence with Format/Extend characters removed; records intact list of (origIndex, code).
    private static func adjusted(_ cps: [UInt32]) -> [(Int, UInt8)] {
        // Keep ignore chars that are "after sot, ParaSep, and within CRLF" (UAX #29 §6.2).
        var out: [(Int, UInt8)] = []
        for (i, cp) in cps.enumerated() {
            let v = SentenceBreak.value(cp)
            if isIgnore(v) {
                // keep if at start (sot), or previous char is ParaSep, or within CRLF
                if i == 0 { out.append((i, v)); continue }
                let prev = SentenceBreak.value(cps[i - 1])
                if isParaSep(prev) { out.append((i, v)); continue }
                if prev == SB.cr && i + 1 < cps.count && SentenceBreak.value(cps[i + 1]) == SB.lf {
                    out.append((i, v)); continue
                }
                continue
            }
            out.append((i, v))
        }
        return out
    }

    static func internalBreaks(_ cps: [UInt32]) -> [Int] {
        guard cps.count > 1 else { return [] }
        let adj = adjusted(cps)
        // Precompute UTF-16 offsets for each index.
        var utf16At = [Int](repeating: 0, count: cps.count + 1)
        for i in 0..<cps.count {
            utf16At[i + 1] = utf16At[i] + (cps[i] <= 0xFFFF ? 1 : 2)
        }

        // Precompute, for each adj position, the index of the first excluded
        // character (ParaSep | SATerm | Upper | Lower | OLetter) at or after
        // it. SB8's forward walk becomes an O(1) lookup instead of a scan to
        // the end of the array (which made segmentation quadratic).
        let n = adj.count
        var nextExcluded = [Int](repeating: -1, count: n + 1)
        for i in stride(from: n - 1, through: 0, by: -1) {
            let v = adj[i].1
            if isParaSep(v) || isSATerm(v) || v == SB.upper || v == SB.lower || v == SB.oLetter {
                nextExcluded[i] = i
            } else {
                nextExcluded[i] = nextExcluded[i + 1]
            }
        }

        // Map each original index to its adj index (-1 if it is an ignore
        // char), then lastAdjUpTo[i] = the adj index of the last non-ignore
        // char at or before original index i. This replaces the per-gap scan
        // of `adj` from the start (O(n) each, O(n^2) total) with an O(1)
        // lookup.
        var origToAdj = [Int](repeating: -1, count: cps.count)
        for (j, (oi, _)) in adj.enumerated() { origToAdj[oi] = j }
        var lastAdjUpTo = [Int](repeating: -1, count: cps.count)
        var last = -1
        for i in 0..<cps.count {
            if origToAdj[i] >= 0 { last = origToAdj[i] }
            lastAdjUpTo[i] = last
        }

        var offsets: [Int] = []
        for i in 0..<cps.count - 1 {
            let gap = i + 1
            if allowsBreakAdjusted(adj: adj, gap: gap, cps: cps,
                                   nextExcluded: nextExcluded,
                                   leftIdxInAdj: lastAdjUpTo[i]) {
                offsets.append(utf16At[gap])
            }
        }
        return offsets
    }

    /// `gap` is an index into the original cps array (0 < gap < cps.count).
    /// `adj` is the adjusted (ignore-removed) sequence.
    /// `leftIdxInAdj` is the adj index of the last non-ignore char at or
    /// before original index `gap - 1` (precomputed by the caller).
    private static func allowsBreakAdjusted(adj: [(Int, UInt8)], gap: Int, cps: [UInt32], nextExcluded: [Int], leftIdxInAdj: Int) -> Bool {
        let cOrig = gap // char index of the right side
        let c = SentenceBreak.value(cps[gap])
        let pIdx = gap - 1
        let p = SentenceBreak.value(cps[pIdx])

        // SB3
        if p == SB.cr && c == SB.lf { return false }

        // SB4: ParaSep ÷
        if isParaSep(p) {
            // adjustment: if the right char is ignore, the break goes after the ParaSep (the ignore belongs to next segment).
            // SB5 means no break before ignore — but SB4 overrides: ParaSep is still ÷.
            // Wait — SB5 says X (Extend|Format)* → X, which effectively says: if the char BEFORE ignore is anything,
            // and the right side is ignore, the ignore "belongs" to the left segment's context.
            // SB4 takes precedence: break after ParaSep. Since SB4 is before SB5 in priority order,
            // we break even if right side is ignore. (SB4 ÷ is unconditional.)
            return true
        }

        // SB5: no break before ignore (but SB4 handled ParaSep above).
        if isIgnore(c) { return false }

        // In the adjusted sequence, the "gap" is at the position after leftIdxInAdj (adj has no entries for ignore chars).
        let left = leftIdxInAdj >= 0 ? adj[leftIdxInAdj].1 : SB.other // default

        // SB6: ATerm × Numeric
        if left == SB.aTerm && c == SB.numeric { return false }

        // SB7: (Upper|Lower) ATerm × Upper
        if c == SB.upper && left == SB.aTerm {
            let prevIdx = leftIdxInAdj - 1
            if prevIdx >= 0 {
                let prev = adj[prevIdx].1
                if prev == SB.upper || prev == SB.lower { return false }
            }
        }

        // SB8: ATerm Close* Sp* × (¬(OLetter|Upper|Lower|ParaSep|SATerm))* Lower
        if leftIdxInAdj >= 0 {
            var j = leftIdxInAdj
            while j >= 0 {
                let v = adj[j].1
                if v == SB.close || v == SB.sp { j -= 1; continue }
                break
            }
            if j >= 0 && adj[j].1 == SB.aTerm {
                var valid = true
                for k in (j + 1)..<(leftIdxInAdj + 1) {
                    let v = adj[k].1
                    if v == SB.close || v == SB.sp { continue }
                    if isSATerm(v) || isParaSep(v) || v == SB.upper || v == SB.lower || v == SB.oLetter {
                        valid = false; break
                    }
                }
                if valid {
                    // Walk forward from gap: skip non-excluded chars; fire if
                    // the first excluded char is Lower. O(1) via nextExcluded.
                    let idx = nextExcluded[leftIdxInAdj + 1]
                    if idx >= 0 && adj[idx].1 == SB.lower { return false }
                }
            }
        }

        // SB8a: SATerm Close* Sp* × (SContinue | SATerm)
        if (c == SB.sContinue || isSATerm(c)) && leftIdxInAdj >= 0 {
            var j = leftIdxInAdj
            while j >= 0 {
                let v = adj[j].1
                if v == SB.close || v == SB.sp { j -= 1; continue }
                break
            }
            if j >= 0 && isSATerm(adj[j].1) { return false }
        }

        // SB9: SATerm Close* × Close — do not break. (SB10 covers Sp/ParaSep right side.)
        if c == SB.close && leftIdxInAdj >= 0 {
            var j = leftIdxInAdj
            while j >= 0 {
                let v = adj[j].1
                if v == SB.close { j -= 1; continue }
                break
            }
            if j >= 0 && isSATerm(adj[j].1) { return false }
        }

        // SB10: SATerm Close* Sp* × (Sp | ParaSep) — do not break.
        if c == SB.sp || isParaSep(c) {
            var j = leftIdxInAdj
            while j >= 0 {
                let v = adj[j].1
                if v == SB.close || v == SB.sp { j -= 1; continue }
                break
            }
            if j >= 0 && isSATerm(adj[j].1) { return false }
        }

        // SB11: SATerm Close* Sp* ParaSep? ÷
        if leftIdxInAdj >= 0 {
            var k = leftIdxInAdj
            if isParaSep(adj[k].1) { k -= 1 } // ParaSep?
            while k >= 0 && adj[k].1 == SB.sp { k -= 1 }
            while k >= 0 && adj[k].1 == SB.close { k -= 1 }
            if k >= 0 && isSATerm(adj[k].1) { return true }
        }

        // SB998
        return false
    }
}

