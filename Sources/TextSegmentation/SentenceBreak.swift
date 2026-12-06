// Sentence boundaries — UAX #29, rules SB1–SB998, Unicode 18.0.0.

import Foundation

/// SB property codes (index into SentenceBreak.values).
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

    /// Ignore-rule exception: gaps after sot, after ParaSep, and within CRLF do not ignore.
    private static func noIgnore(_ cps: [UInt32], gap: Int, prev: UInt8) -> Bool {
        return gap == 1 || isParaSep(prev) || prev == SB.cr
    }

    /// Significant (non-ignored) index strictly before the gap at `gap`.
    private static func significantBefore(_ cps: [UInt32], gap: Int) -> Int {
        let prev = SentenceBreak.value(cps[gap - 1])
        if noIgnore(cps, gap: gap, prev: prev) { return gap - 1 }
        var j = gap - 1
        while j >= 0 && isIgnore(SentenceBreak.value(cps[j])) { j -= 1 }
        return j
    }

    /// Internal break offsets (UTF-16) for `cps`.
    static func internalBreaks(_ cps: [UInt32]) -> [Int] {
        guard cps.count > 1 else { return [] }
        var offsets: [Int] = []
        var utf16 = 0
        for i in 0..<cps.count {
            utf16 += cps[i] <= 0xFFFF ? 1 : 2
            if i < cps.count - 1 && allowsBreak(cps: cps, gap: i + 1) {
                offsets.append(utf16)
            }
        }
        return offsets
    }

    private static func allowsBreak(cps: [UInt32], gap: Int) -> Bool {
        let p = SentenceBreak.value(cps[gap - 1])
        let c = SentenceBreak.value(cps[gap])

        // SB3: CR × LF
        if p == SB.cr && c == SB.lf { return false }

        // SB4: ParaSep ÷
        if isParaSep(p) { return true }

        // SB5 (modified): (¬Sep) × (Extend | Format) → no break.
        // Exceptions: after sot, after ParaSep (handled above), and within CRLF.
        let ignoreApplies = !noIgnore(cps, gap: gap, prev: p)
        let sigIdx = significantBefore(cps, gap: gap)
        if ignoreApplies && isIgnore(c) {
            // Left side is non-Sep by definition (ParaSep handled); do not break.
            return false
        }

        // SB6: ATerm × Numeric
        if sigIdx >= 0 && SentenceBreak.value(cps[sigIdx]) == SB.aTerm && c == SB.numeric {
            return false
        }

        // SB7: (Upper | Lower) ATerm × Upper
        if c == SB.upper && sigIdx >= 0 && SentenceBreak.value(cps[sigIdx]) == SB.aTerm {
            var k = sigIdx - 1
            while k >= 0 && isIgnore(SentenceBreak.value(cps[k])) { k -= 1 }
            if k >= 0 {
                let v = SentenceBreak.value(cps[k])
                if v == SB.upper || v == SB.lower { return false }
            }
        }

        // SB8: ATerm Close* Sp* × (¬(OLetter|Upper|Lower|ParaSep|SATerm))* Lower
        if c == SB.lower && sigIdx >= 0 {
            var k = sigIdx
            while k >= 0 {
                let v = SentenceBreak.value(cps[k])
                if v == SB.close || v == SB.sp || isIgnore(v) { k -= 1; continue }
                break
            }
            if k >= 0 && SentenceBreak.value(cps[k]) == SB.aTerm {
                var valid = true
                for j in (k + 1)..<gap {
                    let v = SentenceBreak.value(cps[j])
                    if v == SB.close || v == SB.sp || isIgnore(v) { continue }
                    if isSATerm(v) || isParaSep(v) || v == SB.upper || v == SB.lower || v == SB.oLetter { valid = false; break }
                }
                if valid { return false }
            }
        }

        // SB8a: SATerm Close* Sp* × (SContinue | SATerm)
        if c == SB.sContinue || isSATerm(c) {
            var k = sigIdx
            while k >= 0 {
                let v = SentenceBreak.value(cps[k])
                if v == SB.close || v == SB.sp || isIgnore(v) { k -= 1; continue }
                break
            }
            if k >= 0 && isSATerm(SentenceBreak.value(cps[k])) { return false }
        }

        // SB9: SATerm Close* × (Close | Sp | ParaSep)
        if c == SB.close || c == SB.sp || isParaSep(c) {
            var k = sigIdx
            while k >= 0 {
                let v = SentenceBreak.value(cps[k])
                if v == SB.close || isIgnore(v) { k -= 1; continue }
                break
            }
            if k >= 0 && isSATerm(SentenceBreak.value(cps[k])) { return true }
        }

        // SB10: SATerm Close* Sp* × (Sp | ParaSep)
        if c == SB.sp || isParaSep(c) {
            var k = sigIdx
            while k >= 0 {
                let v = SentenceBreak.value(cps[k])
                if v == SB.close || v == SB.sp || isIgnore(v) { k -= 1; continue }
                break
            }
            if k >= 0 && isSATerm(SentenceBreak.value(cps[k])) { return true }
        }

        // SB11: SATerm Close* Sp* ParaSep? ÷
        if sigIdx >= 0 && isSATerm(SentenceBreak.value(cps[sigIdx])) {
            var k = gap - 1
            while k >= 0 && isIgnore(SentenceBreak.value(cps[k])) { k -= 1 }
            if k >= 0 && isParaSep(SentenceBreak.value(cps[k])) {
                k -= 1
                while k >= 0 && isIgnore(SentenceBreak.value(cps[k])) { k -= 1 }
            }
            while k >= 0 {
                let v = SentenceBreak.value(cps[k])
                if v == SB.close || v == SB.sp || isIgnore(v) { k -= 1; continue }
                break
            }
            if k >= 0 && isSATerm(SentenceBreak.value(cps[k])) { return true }
        }

        // SB998: Any × Any — Otherwise, do not break.
        return false
    }
}
