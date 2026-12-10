// LineWrapper — greedy line wrapping over line-break opportunities.
//
// A wrapped line is a contiguous run of grapheme clusters. Lines are
// separated at line-break opportunities (UAX #14). When a line exceeds
// the maximum width, the wrapper breaks at the last opportunity that
// keeps the line within the limit. If a single cluster is wider than
// the limit on its own, it forms a line by itself (the only case in
// which a line may exceed the limit).
//
// A trailing space stays with the line it follows (the break
// opportunity after a space is the one taken, so the space is part of
// the preceding line).
//
// All offsets are UTF-16 code-unit offsets, matching the convention of
// `GraphemeBreaker.internalBreaks` and `LineBreaker.internalBreaks`.

public enum LineWrapper {
    /// How line width is measured.
    public enum WidthUnit: Sendable {
        /// Terminal columns (East Asian Wide/Fullwidth = 2, combining
        /// marks and zero-width characters = 0, emoji presentation = 2).
        case columns
        /// Grapheme clusters (each cluster counts as 1).
        case clusters
    }

    /// Wrapping options.
    public struct Options: Sendable {
        /// Maximum line width in `unit`.
        public var maxWidth: Int
        /// Unit used to measure width.
        public var unit: WidthUnit
        /// When true, a run of clusters with no break opportunity that
        /// exceeds `maxWidth` is broken at the width limit rather than
        /// emitted as one over-wide line.
        public var breakInsideWord: Bool

        public init(maxWidth: Int, unit: WidthUnit = .columns, breakInsideWord: Bool = false) {
            self.maxWidth = maxWidth
            self.unit = unit
            self.breakInsideWord = breakInsideWord
        }
    }

    /// A single wrapped line.
    public struct Line: Sendable, Equatable {
        /// The text of the line (grapheme clusters joined).
        public let text: String
        /// Width of the line in the wrapper's unit.
        public let width: Int
    }

    /// Wrap `text` into lines no wider than `options.maxWidth`.
    ///
    /// Returns one line per output row. A line is wider than the limit
    /// only when a single cluster is wider than the limit on its own
    /// (and `breakInsideWord` is false).
    public static func wrap(_ text: String, options: Options) -> [Line] {
        let utf16 = Array(text.utf16)
        let cps = text.unicodeScalars.map { $0.value }
        guard !cps.isEmpty else { return [] }

        // UTF-16 offset of each code point (start of the scalar).
        var cpUtf16: [Int] = []
        var u = 0
        for cp in cps {
            cpUtf16.append(u)
            u += cp <= 0xFFFF ? 1 : 2
        }
        let total = utf16.count

        // Grapheme cluster boundaries (UTF-16 offsets).
        let gInner = GraphemeBreaker.internalBreaks(cps)
        let gOffsets = [0] + gInner + [total]
        let nClusters = gOffsets.count - 1

        // Line-break opportunities (UTF-16 offsets), excluding 0 and end,
        // with the kind of each: mandatory breaks (LB4/LB5) end a line
        // whatever the width; allowed breaks are used only when the width
        // runs out.
        let lInner = LineBreaker.internalBreaks(cps)
        let mandatoryBreaks = Set(LineBreaker.breaks(in: text)
            .filter { $0.kind == .mandatory }
            .map { $0.utf16Offset })

        // Width per cluster. Walk code points in order; each belongs to
        // the cluster whose UTF-16 span contains its start offset.
        var clusterWidths: [Int] = Array(repeating: 0, count: nClusters)
        var k = 0
        for (idx, cp) in cps.enumerated() {
            let off = cpUtf16[idx]
            while k < nClusters - 1 && gOffsets[k + 1] <= off { k += 1 }
            if options.unit == .columns {
                clusterWidths[k] += DisplayWidth.width(cp)
            }
        }
        if options.unit == .clusters {
            for i in 0..<nClusters { clusterWidths[i] = 1 }
        }

        // Candidate break points: the cluster index after which a line
        // may end. A break opportunity at UTF-16 offset `o` falls after
        // the last cluster whose end is at or before `o`. Mandatory
        // opportunities are recorded separately (ascending cluster
        // indices) so the greedy loop can end a line at the next one in
        // O(log n) whatever the width.
        var breakAfter: Set<Int> = [nClusters - 1]
        var mandatoryClusters: [Int] = []
        for o in lInner {
            var lo = 0, hi = nClusters - 1
            while lo <= hi {
                let mid = (lo + hi) / 2
                if gOffsets[mid + 1] <= o { lo = mid + 1 } else { hi = mid - 1 }
            }
            let ci = lo - 1
            if ci >= 0 && ci < nClusters {
                breakAfter.insert(ci)
                if mandatoryBreaks.contains(o) {
                    mandatoryClusters.append(ci)
                }
            }
        }
        // lInner is ascending, so mandatoryClusters is too; de-duplicate.
        var uniqueMandatory: [Int] = []
        uniqueMandatory.reserveCapacity(mandatoryClusters.count)
        var lastCI = -1
        for ci in mandatoryClusters where ci != lastCI {
            uniqueMandatory.append(ci)
            lastCI = ci
        }

        func makeLine(_ from: Int, _ to: Int) -> Line {
            // Trim space clusters at either end: a trailing space is the
            // separator that belongs to the break (UAX #14 LB20 breaks
            // after the space), and a leading space is the separator from
            // the previous line. Neither is rendered on the line. A
            // cluster counts as a space if its first scalar is U+0020
            // (covers space + combining-mark clusters).
            func isSpace(_ ci: Int) -> Bool {
                let a = gOffsets[ci], b = gOffsets[ci + 1]
                guard a < b else { return false }
                let first = utf16[a]
                return first == 0x20
            }
            var lo = from
            var hi = to
            while lo <= hi && isSpace(lo) { lo += 1 }
            while hi >= lo && isSpace(hi) { hi -= 1 }
            if hi < lo { return Line(text: "", width: 0) }
            let a = gOffsets[lo], b = gOffsets[hi + 1]
            var sub = String(utf16CodeUnits: Array(utf16[a..<b]), count: b - a)
            // A trailing hard break (BK/CR/LF/NL) is the line separator:
            // it ends the line and is not part of the line's text.
            while let last = sub.unicodeScalars.last,
                  last.value == 0x000A || last.value == 0x000D
                    || last.value == 0x0085 || last.value == 0x2028 || last.value == 0x2029 {
                sub.unicodeScalars.removeLast()
            }
            var w = 0
            for ci in lo...hi { w += clusterWidths[ci] }
            return Line(text: sub, width: w)
        }

        // Suffix sum of cluster widths: suffix[i] = total width of
        // clusters i..<nClusters. Lets the greedy loop read the remaining
        // width in O(1) instead of rescanning the whole run per line
        // (which made wrapping quadratic).
        var suffix = [Int](repeating: 0, count: nClusters + 1)
        for i in stride(from: nClusters - 1, through: 0, by: -1) {
            suffix[i] = suffix[i + 1] + clusterWidths[i]
        }

        // Greedy wrap.
        var lines: [Line] = []
        var start = 0
        var mIdx = 0  // index into uniqueMandatory of the next candidate
        while start < nClusters {
            // A mandatory break (LB4/LB5) ends the line whatever the
            // width: take the first one at or after the current cluster.
            // Binary search keeps this O(log n) per line.
            var loM = mIdx, hiM = uniqueMandatory.count - 1
            var mandatory = -1
            while loM <= hiM {
                let mid = (loM + hiM) / 2
                if uniqueMandatory[mid] < start {
                    loM = mid + 1
                } else {
                    mandatory = uniqueMandatory[mid]
                    hiM = mid - 1
                }
            }
            if mandatory >= start {
                mIdx = loM
                lines.append(makeLine(start, mandatory))
                start = mandatory + 1
                continue
            }

            // Total width of the remaining run.
            let remaining = suffix[start]

            if remaining <= options.maxWidth {
                // Everything left fits on one line.
                lines.append(makeLine(start, nClusters - 1))
                break
            }

            // Find the last cluster that fits within the limit, and the
            // last break opportunity at or before it.
            var sum = 0
            var end = start - 1
            for ci in start..<nClusters {
                sum += clusterWidths[ci]
                if sum <= options.maxWidth {
                    end = ci
                } else {
                    break
                }
            }

            // Last break opportunity at or before `end` (walk backward).
            var lastBreak = -1
            var ci = end
            while ci >= start {
                if breakAfter.contains(ci) { lastBreak = ci; break }
                ci -= 1
            }

            if lastBreak >= start {
                // Break at the last opportunity within the limit.
                lines.append(makeLine(start, lastBreak))
                start = lastBreak + 1
            } else if options.breakInsideWord && end >= start {
                // No opportunity within the limit; break at the limit.
                lines.append(makeLine(start, end))
                start = end + 1
            } else {
                // No opportunity within the limit and no breakInsideWord:
                // do not split a word. Break at the next opportunity
                // (even if over-wide); if there is none, emit the whole
                // remaining run.
                var next = -1
                for ci in start..<nClusters where breakAfter.contains(ci) {
                    next = ci
                    break
                }
                let last = next >= start ? next : nClusters - 1
                lines.append(makeLine(start, last))
                start = last + 1
            }
        }
        return lines
    }
}
