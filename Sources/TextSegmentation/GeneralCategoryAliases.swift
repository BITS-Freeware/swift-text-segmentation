// Named aliases for the GeneralCategory property values, so the
// word-like helper can test a category without repeating a linear search
// of `values` per scalar. The generated `GeneralCategory` table lists the
// categories in code order in `values`; these are cached indices into it.

extension GeneralCategory {
    /// Index of "Ll" (letter, lower case).
    static let ll: UInt8 = UInt8(GeneralCategory.values.firstIndex(of: "Ll")!)
    /// Index of "Lm" (letter, modifier).
    static let lm: UInt8 = UInt8(GeneralCategory.values.firstIndex(of: "Lm")!)
    /// Index of "Lo" (letter, other) — covers ideographs.
    static let lo: UInt8 = UInt8(GeneralCategory.values.firstIndex(of: "Lo")!)
    /// Index of "Lu" (letter, upper case).
    static let lu: UInt8 = UInt8(GeneralCategory.values.firstIndex(of: "Lu")!)
}