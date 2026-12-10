// DisplayWidth — terminal display width for grapheme clusters.
//
// Width classes (per code point):
//   0 — combining marks (GraphemeBreak Extend) and zero-width characters
//   1 — narrow (default)
//   2 — East Asian Wide, Fullwidth, or emoji presentation
//
// A grapheme cluster's width is the sum of its code points' widths.
// Because combining marks and zero-width characters contribute 0,
// a cluster's width equals the width of its base character.

public enum DisplayWidth {
    /// Width of a single code point in terminal columns.
    public static func width(_ cp: UInt32) -> Int {
        // Combining marks: zero width.
        if GraphemeBreak.value(cp) == 2 { return 0 }
        // Zero-width characters: zero width.
        if isZeroWidth(cp) { return 0 }
        // East Asian Wide and Fullwidth: two columns.
        let eaw = EastAsianWidth.value(cp)
        if eaw == 5 || eaw == 1 { return 2 } // W=5, F=1
        // Emoji presentation: two columns.
        if ExtendedPictographic.value(cp) == 1 { return 2 }
        return 1
    }

    /// Width of a grapheme cluster (array of code points) in terminal columns.
    public static func width(of cluster: [UInt32]) -> Int {
        cluster.reduce(0) { $0 + width($1) }
    }

    /// Total width of a string in terminal columns.
    ///
    /// Because combining marks and zero-width characters contribute 0,
    /// this equals the sum of the widths of all code points.
    public static func width(of text: String) -> Int {
        text.unicodeScalars.reduce(0) { $0 + width($1.value) }
    }

    /// Total width of a string measured in grapheme clusters.
    public static func clusterCount(of text: String) -> Int {
        let cps = text.unicodeScalars.map { $0.value }
        guard !cps.isEmpty else { return 0 }
        let inner = GraphemeBreaker.internalBreaks(cps)
        return inner.count + 1
    }
    // MARK: - Zero-width characters

    /// Code points that occupy zero columns in terminal display.
    private static func isZeroWidth(_ cp: UInt32) -> Bool {
        switch cp {
        case 0x00AD,        // Soft Hyphen
             0x034F,        // Combining Grapheme Joiner
             0x115F, 0x1160, // Hangul Choseong Filler
             0x17B4...0x17B7, // Baliya
             0x17BE, 0x17BF,  // Baliya
             0x180B, 0x180C,  // Mongolian Filler
             0x200B,        // Zero Width Space
             0x200C,        // Zero Width Non-Joiner
             0x200D,        // Zero Width Joiner
             0x200E, 0x200F, // LRM, RLM
             0x202A...0x202E, // Invisible operators
             0x2060,        // Word Joiner
             0x2061,        // Function Application
             0x2062,        // Language Tag
             0x2063...0x206F, // Invisible operators
             0xFEFF:        // BOM / Zero Width No-Break Space
            return true
        default:
            return false
        }
    }
}
