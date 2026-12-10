# swift-text-segmentation

Unicode text segmentation and line breaking for Swift: word and sentence
boundaries (UAX #29), line-break opportunities and greedy line wrapping
(UAX #14), and grapheme clusters, all held to the Unicode Consortium's own
conformance tests, with the same results on every platform. No dependencies.
Works on macOS, iOS and Linux.

Status: early development. See `ROADMAP.md` and `STATUS.md`. License: MIT.

## Usage

All boundaries are reported as UTF-16 code-unit offsets into the input
string, including offset 0. `internalOffsets` drops the leading 0.

### Grapheme clusters

```swift
import TextSegmentation

let text = "cafe\u{301}" // e + U+0301 combining acute
let offsets = TextSegmenter.boundaries(.grapheme, in: text).utf16Offsets
// [0, 1, 2, 3, 5] — the combining mark stays with the e
```

### Word boundaries

```swift
let text = "Hello, world! This is a test."
let offsets = TextSegmenter.boundaries(.word, in: text).utf16Offsets
// [0, 5, 6, 7, 12, 13, 14, 18, 19, 21, 22, 23, 24, 28, 29]
```

### Sentence boundaries

```swift
let text = "First sentence. Second one! Third."
let offsets = TextSegmenter.boundaries(.sentence, in: text).utf16Offsets
// [0, 16, 28, 34]
```

### Line-break opportunities

```swift
let text = "hello world"
let offsets = TextSegmenter.boundaries(.line, in: text).utf16Offsets
// [0, 6, 11] — a break before the space and at the start of the next word
```

### Line wrapping

`LineWrapper` wraps at line-break opportunities, measuring in terminal
columns (the default) or in grapheme clusters.

```swift
let options = LineWrapper.Options(maxWidth: 10)
let lines = LineWrapper.wrap("The quick brown fox", options: options)
// ["The quick", "brown fox"]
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
