# swift-text-segmentation

Unicode text segmentation and line breaking for Swift: word and sentence
boundaries (UAX #29), line-break opportunities and greedy line wrapping
(UAX #14), and grapheme clusters, all held to the Unicode Consortium's own
conformance tests, with the same results on every platform. No dependencies.
Works on macOS, iOS, and Linux.

Status: 0.2.0, the first complete release; see `CHANGELOG.md`. License: MIT.

## Install

Add the package to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/BITS-Freeware/swift-text-segmentation.git", from: "0.2.0"),
],
targets: [
    .target(name: "MyTarget", dependencies: [
        .product(name: "TextSegmentation", package: "swift-text-segmentation"),
    ]),
]
```

The package requires Swift 5.10 or later.

## Usage

Boundaries are reported three ways: as `String.Index` values, as UTF-16
code-unit offsets, and as UTF-8 byte offsets. All offset forms include
offset 0 (the start of the text) and the end of the text; `internalOffsets`
and `internalUTF8Offsets` drop those. The same boundaries are available
over `String`, `Substring`, and raw UTF-8 buffers, read through an iterator
so the text is never copied.

### Grapheme clusters

```swift
import TextSegmentation

let text = "cafe\u{301}" // e + U+0301 combining acute
TextSegmenter.boundaries(.grapheme, in: text).utf16Offsets
// [0, 1, 2, 3, 5] — the combining mark stays with the e
TextSegmenter.boundaries(.grapheme, in: text).utf8Offsets
// [0, 1, 2, 3, 6]
```

### Word boundaries

```swift
let text = "Hello, world! This is a test."
TextSegmenter.boundaries(.word, in: text).utf16Offsets
// [0, 5, 6, 7, 12, 13, 14, 18, 19, 21, 22, 23, 24, 28, 29]
```

### Word-like segments

`wordLikeSegments` yields only the word-boundary segments that contain a
letter, a number, or an ideograph, skipping runs of spaces, punctuation,
emoji, and regional indicators (see `docs/decisions/0005`).

```swift
let text = "Hello, world! This is a test."
Array(TextSegmenter.wordLikeSegments(in: text))
// ["Hello", "world", "This", "is", "a", "test"]
```

### Sentence boundaries

```swift
let text = "First sentence. Second one! Third."
TextSegmenter.boundaries(.sentence, in: text).utf16Offsets
// [0, 16, 28, 34]
```

### Line-break opportunities

```swift
let text = "hello world"
TextSegmenter.boundaries(.line, in: text).utf16Offsets
// [0, 6, 11] — a break before the space and at the start of the next word
```

Each line break also reports its kind: mandatory (LB4/LB5 — after BK, CR,
LF, NL, or CR LF, the line ends here whatever the width) or allowed.

```swift
TextSegmenter.lineBreaks(in: "a\nb c")
// [LineBreak(utf16Offset: 2, kind: .mandatory),
//  LineBreak(utf16Offset: 4, kind: .allowed)]
```

### Line wrapping

`LineWrapper` wraps at line-break opportunities, measuring in terminal
columns (the default) or in grapheme clusters. A mandatory break ends the
line whatever the width.

```swift
let options = LineWrapper.Options(maxWidth: 10)
let lines = LineWrapper.wrap("The quick brown fox", options: options)
// ["The quick", "brown fox"]

LineWrapper.wrap("a\nb", options: LineWrapper.Options(maxWidth: 80))
// ["a", "b"] — the newline ends the line
```

### Segments

`segments` is a lazy sequence of the `Substring`s between consecutive
boundaries, for graphemes, words, sentences, or lines. Slicing does not
copy.

```swift
Array(TextSegmenter.segments(.grapheme, in: "cafe\u{301}"))
// ["c", "a", "f", "é"]
```

### String.Index and raw UTF-8 buffers

```swift
TextSegmenter.indices(.grapheme, in: "cafe\u{301}").count // 5
let bytes = Array("cafe\u{301}".utf8)
TextSegmenter.boundaries(.grapheme, in: bytes).utf16Offsets // [0, 1, 2, 3, 5]
```

### Display width

`DisplayWidth` reports the terminal width of a string in columns: 0 for
combining marks and zero-width characters, 1 for narrow characters, 2 for
wide (East Asian) and emoji-presentation characters.

```swift
DisplayWidth.width(of: "hi")   // 2
DisplayWidth.width(of: "あ")   // 2 (wide)
DisplayWidth.width(of: "a\u{301}") // 1 (the combining mark is 0)
```

The examples above are verified against the real API by
`Tests/TextSegmentationTests/READMEExamplesTests.swift`.