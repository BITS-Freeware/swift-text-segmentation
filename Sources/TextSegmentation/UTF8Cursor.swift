// A scalar cursor over UTF-8 text: the single place the rules read text
// from. The cursor decodes UTF-8 code points through an iterator over the
// UTF-8 bytes — the text itself is never copied — and records the
// position bookkeeping the rules need: the UTF-16 offset of every scalar
// boundary and the UTF-16 width of every scalar.
//
// Works over any sequence of UTF-8 bytes: `String.UTF8View`,
// `Substring.UTF8View`, `UnsafeBufferPointer<UInt8>`, `[UInt8]`, and so on.

/// Decodes code points from UTF-8 bytes without copying the text,
/// recording UTF-16 offsets as it goes.
struct UTF8Cursor {
    /// Code points in order.
    private(set) var scalars: [UInt32] = []
    /// UTF-16 offset of each scalar's first code unit; `utf16Offsets[n]`
    /// is the offset of the boundary after scalar n (and the UTF-16
    /// length of the text for `n == scalars.count`).
    private(set) var utf16Offsets: [Int] = [0]
    /// UTF-8 byte width of each scalar.
    private(set) var widths: [Int] = []

    init<C: Sequence>(_ bytes: C) where C.Element == UInt8 {
        var it = bytes.makeIterator()
        var utf16 = 0
        while let b0 = it.next() {
            let cp: UInt32
            let len: Int
            if b0 & 0x80 == 0 {
                cp = UInt32(b0); len = 1
            } else if b0 & 0xE0 == 0xC0, let b1 = it.next() {
                cp = UInt32(b0 & 0x1F) << 6 | UInt32(b1 & 0x3F); len = 2
            } else if b0 & 0xF0 == 0xE0, let b1 = it.next(), let b2 = it.next() {
                cp = UInt32(b0 & 0x0F) << 12 | UInt32(b1 & 0x3F) << 6 | UInt32(b2 & 0x3F); len = 3
            } else if b0 & 0xF8 == 0xF0, let b1 = it.next(), let b2 = it.next(), let b3 = it.next() {
                cp = UInt32(b0 & 0x07) << 18 | UInt32(b1 & 0x3F) << 12 | UInt32(b2 & 0x3F) << 6 | UInt32(b3 & 0x3F); len = 4
            } else {
                // Truncated or invalid sequence: skip the lead byte.
                continue
            }
            scalars.append(cp)
            utf16 += cp <= 0xFFFF ? 1 : 2
            utf16Offsets.append(utf16)
            widths.append(len)
        }
    }

    /// Number of scalars.
    var count: Int { scalars.count }

    /// The scalar at `index`.
    subscript(index: Int) -> UInt32 { scalars[index] }

    /// Total UTF-16 length of the text.
    var utf16Count: Int {
        utf16Offsets.count > 1 ? utf16Offsets[utf16Offsets.count - 1] : 0
    }

    /// UTF-8 byte width of a code point.
    static func utf8Width(_ cp: UInt32) -> Int {
        if cp <= 0x7F { return 1 }
        if cp <= 0x7FF { return 2 }
        if cp <= 0xFFFF { return 3 }
        return 4
    }
}