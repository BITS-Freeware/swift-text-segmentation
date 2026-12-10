// Word boundaries — UAX #29, rules WB1–WB999, Unicode 18.0.0.
//
// Same algorithmic structure as the grapheme breaker: decide each gap by
// applying the rules in order; the first match wins. Per section 6.2, Format
// and Extend characters are ignored when deciding the boundary, except
// immediately after sot, CR, LF and Newline.

import Foundation

private enum WB {
    static let aLetter: UInt8 = 0
    static let cr: UInt8 = 1
    static let doubleQuote: UInt8 = 2
    static let extend: UInt8 = 3
    static let extendNumLet: UInt8 = 4
    static let format: UInt8 = 5
    static let hebrewLetter: UInt8 = 6
    static let katakana: UInt8 = 7
    static let lf: UInt8 = 8
    static let midLetter: UInt8 = 9
    static let midNum: UInt8 = 10
    static let midNumLet: UInt8 = 11
    static let newline: UInt8 = 12
    static let numeric: UInt8 = 13
    static let other: UInt8 = 14
    static let regionalIndicator: UInt8 = 15
    static let singleQuote: UInt8 = 16
    static let wsgSpace: UInt8 = 17
    static let zwj: UInt8 = 18
}

enum WordBreaker {
    /// True when any scalar in the segment is word-building: a Word_Break
    /// value of AL, AHLetter, Numeric, Katakana, ExtendNumLet, or
    /// Hebrew_Letter, or a General_Category of Lo/Ll/Lu/Lm (which covers
    /// ideographs, which UAX #29 leaves as Word_Break=Other); see
    /// docs/decisions/0005.
    static func isWordLike<S: Sequence>(_ scalars: S) -> Bool where S.Element == Unicode.Scalar {
        for scalar in scalars {
            let v = scalar.value
            switch WordBreak.value(v) {
            case WB.aLetter, WB.numeric, WB.katakana, WB.extendNumLet, WB.hebrewLetter:
                return true
            default:
                break
            }
            // Ideographs and other letters UAX #29 leaves as Other.
            let gc = GeneralCategory.value(v)
            if gc == GeneralCategory.lo || gc == GeneralCategory.ll || gc == GeneralCategory.lu || gc == GeneralCategory.lm {
                return true
            }
        }
        return false
    }
    private static func significantValue(_ cps: [UInt32], from idx: Int) -> UInt8? {
        var j = idx
        while j >= 0 {
            let v = WordBreak.value(cps[j])
            if isIgnore(v) { j -= 1; continue }
            return v
        }
        return nil
    }

    private static func significantIndex(_ cps: [UInt32], from idx: Int) -> Int? {
        var j = idx
        while j >= 0 {
            let v = WordBreak.value(cps[j])
            if isIgnore(v) { j -= 1; continue }
            return j
        }
        return nil
    }
    private static func significantNext(_ cps: [UInt32], from idx: Int) -> UInt8? {
        var j = idx
        while j < cps.count {
            let v = WordBreak.value(cps[j])
            if isIgnore(v) { j += 1; continue }
            return v
        }
        return nil
    }

    /// Internal break offsets (UTF-16) for `cps`.
    static func internalBreaks(_ cps: [UInt32]) -> [Int] {
        guard cps.count > 1 else { return [] }
        var offsets: [Int] = []
        var utf16 = 0
        for i in 0..<cps.count {
            utf16 += cps[i] <= 0xFFFF ? 1 : 2
            if i < cps.count - 1 && allowsBreak(before: cps[i + 1], after: cps[i], cps: cps, i: i + 1) {
                offsets.append(utf16)
            }
        }
        return offsets
    }

    private static func isAHLetter(_ v: UInt8) -> Bool {
        v == WB.aLetter || v == WB.hebrewLetter
    }

    private static func isMidNumLetQ(_ v: UInt8) -> Bool {
        v == WB.midNumLet || v == WB.singleQuote
    }

    private static func isIgnore(_ v: UInt8) -> Bool {
        v == WB.extend || v == WB.format || v == WB.zwj
    }

    private static func allowsBreak(before cur: UInt32, after prev: UInt32, cps: [UInt32], i: Int) -> Bool {
        let curVal = WordBreak.value(cur)

        // WB3: CR × LF
        if WordBreak.value(prev) == WB.cr && curVal == WB.lf { return false }

        // WB3a / WB3b: newlines / CR / LF break around them
        if WordBreak.value(prev) == WB.newline || WordBreak.value(prev) == WB.cr || WordBreak.value(prev) == WB.lf {
            return true
        }
        if curVal == WB.newline || curVal == WB.lf || curVal == WB.cr {
            return true
        }

        // Ignore Format/Extend/ZWJ per 6.2, except after sot / CR / LF / Newline.
        let rawPrev = WordBreak.value(prev)
        // Find the nearest significant char before this gap, skipping
        // Format/Extend/ZWJ (they are ignored per 6.2, except right after
        // sot/CR/LF/Newline, which are already handled above).
        let significant = significantValue(cps, from: i - 1) ?? WB.other

        // No break before Format/Extend/ZWJ.
        if isIgnore(curVal) { return false }

        // WB3c: ZWJ × Extended_Pictographic
        if rawPrev == WB.zwj && ExtendedPictographic.value(cur) == 1 { return false }

        // WB3d: WSegSpace × WSegSpace. Skipped when a Format/Extend/ZWJ
        // sits between the two Spaces — those ignored chars place the
        // break position after them (no break before them).
        if significant == WB.wsgSpace && curVal == WB.wsgSpace && rawPrev == WB.wsgSpace { return false }

        // WB5: AHLetter × AHLetter
        if isAHLetter(significant) && isAHLetter(curVal) { return false }

        // WB6: AHLetter × (MidLetter | MidNumLetQ) AHLetter
        if isAHLetter(significant) && (curVal == WB.midLetter || isMidNumLetQ(curVal)) && i + 1 < cps.count {
            if let next = significantNext(cps, from: i + 1), isAHLetter(next) { return false }
        }

        // WB7: AHLetter (MidLetter | MidNumLetQ) × AHLetter
        if isAHLetter(curVal) && i - 1 >= 0 {
            let mid = significant
            if mid == WB.midLetter || isMidNumLetQ(mid) {
                if let midIdx = significantIndex(cps, from: i - 1), let far = significantValue(cps, from: midIdx - 1), isAHLetter(far) { return false }
            }
        }

        // WB7a: Hebrew_Letter × Single_Quote
        if significant == WB.hebrewLetter && curVal == WB.singleQuote { return false }

        // WB7b: Hebrew_Letter × Double_Quote Hebrew_Letter
        if significant == WB.hebrewLetter && curVal == WB.doubleQuote && i + 1 < cps.count {
            if significantNext(cps, from: i + 1) == WB.hebrewLetter { return false }
        }

        // WB7c: Hebrew_Letter Double_Quote × Hebrew_Letter
        if curVal == WB.hebrewLetter && i - 1 >= 0 && significant == WB.doubleQuote {
            if let midIdx = significantIndex(cps, from: i - 1), significantValue(cps, from: midIdx - 1) == WB.hebrewLetter { return false }
        }

        // WB8: Numeric × Numeric
        if significant == WB.numeric && curVal == WB.numeric { return false }

        // WB9: AHLetter × Numeric
        if isAHLetter(significant) && curVal == WB.numeric { return false }

        // WB10: Numeric × AHLetter
        if significant == WB.numeric && isAHLetter(curVal) { return false }

        // WB11: Numeric (MidNum | MidNumLetQ) × Numeric
        if curVal == WB.numeric && significant == WB.midNum && i - 2 >= 0 {
            if let midIdx = significantIndex(cps, from: i - 1), significantValue(cps, from: midIdx - 1) == WB.numeric { return false }
        }
        if curVal == WB.numeric && isMidNumLetQ(significant) && significant != WB.midNum {
            if let midIdx = significantIndex(cps, from: i - 1), significantValue(cps, from: midIdx - 1) == WB.numeric { return false }
        }

        // WB12: Numeric × (MidNum | MidNumLetQ) Numeric
        if significant == WB.numeric && (curVal == WB.midNum || isMidNumLetQ(curVal)) && i + 1 < cps.count {
            if significantNext(cps, from: i + 1) == WB.numeric { return false }
        }

        // WB13: Katakana × Katakana
        if significant == WB.katakana && curVal == WB.katakana { return false }

        // WB13a: (AHLetter | Numeric | Katakana | ExtendNumLet) × ExtendNumLet
        if (isAHLetter(significant) || significant == WB.numeric || significant == WB.katakana || significant == WB.extendNumLet)
            && curVal == WB.extendNumLet { return false }

        // WB13b: ExtendNumLet × (AHLetter | Numeric | Katakana)
        if significant == WB.extendNumLet && (isAHLetter(curVal) || curVal == WB.numeric || curVal == WB.katakana) { return false }

        // WB15 / WB16: emoji flags — odd number of RI before the gap.
        if curVal == WB.regionalIndicator {
            var count = 0
            var j = i - 1
            while j >= 0 {
                let v = WordBreak.value(cps[j])
                if isIgnore(v) { j -= 1; continue }
                if v == WB.regionalIndicator { count += 1; j -= 1; continue }
                break
            }
            if count % 2 == 1 { return false }
        }

        // WB999: break
        return true
    }
}
