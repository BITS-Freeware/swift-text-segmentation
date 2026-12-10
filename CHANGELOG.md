# Changelog

All notable changes to this project are documented here.

## 0.2.0 — 2026-12-10

Closes the gaps a review of 0.1.0 found: the API now reports every
boundary form the design fixed on, and the property tables leave the
public API.

### Changed

- **The generated property tables are no longer public.** They are
  internal and emitted as string literals decoded at first use, so a
  growing table cannot take the compiler past its memory on Linux. This
  is why the release is 0.2.0 rather than 0.1.1.
- `LineBreak.swift` (468 lines) is split into the shared line-break core
  and eight rule-group files, every file under 400 lines.

### Added

- Boundaries are reported as `String.Index` values, UTF-16 code-unit
  offsets, and UTF-8 byte offsets, over `String`, `Substring`, and raw
  UTF-8 buffers (`UnsafeBufferPointer<UInt8>` and any contiguous `UInt8`
  sequence), read through an iterator so the text is never copied.
- Lazy sequences of segments (`Substring`s) for grapheme clusters,
  words, sentences, and lines: `TextSegmenter.segments(_:in:)`.
- `TextSegmenter.wordLikeSegments(in:)`: a lazy sequence of the
  word-boundary segments that contain a letter, a number, or an
  ideograph, skipping runs of spaces, punctuation, emoji, and regional
  indicators (decision `docs/decisions/0005`).
- Each line break reports its kind — mandatory (LB4/LB5: after BK, CR,
  LF, NL, or CR LF) or allowed — through
  `TextSegmenter.lineBreaks(in:)` and
  `TextSegmenter.lineBreakKind(at:in:)`. The wrapper ends a line at
  every mandatory break whatever the width.
- A test per numbered rule: GB1–GB999, WB1–WB999, SB1–SB998, and
  LB1–LB31 with LB8a, LB15a–LB15d, LB20a, LB21a, LB21b, LB28a, LB30a,
  and LB30b as their own tests.
- A scaling check wired into `scripts/check.sh`: every API runs on 1 MB
  and 4 MB of the seeded text and the check fails when the larger run
  takes more than 8 times as long (`TextSegmentationBenchmark
  --scaling`).
- `docs/PERF.md` records Release-build throughput (the configuration
  real use runs in) and the scaling ratios; the Debug numbers are gone.

## 0.1.0 — 2026-12-10

First release.

### Added
- Grapheme cluster, word, and sentence boundaries (UAX #29), and
  line-break opportunities (UAX #14), held to the Unicode Consortium's
  conformance test files: GraphemeBreakTest 853/853, WordBreakTest
  1944/1944, SentenceBreakTest 512/512, LineBreakTest 19346/19346.
- `TextSegmenter.boundaries(_:in:)` returning UTF-16 offsets for each
  `BreakKind` (grapheme, word, sentence, line).
- `LineWrapper` for greedy line wrapping at line-break opportunities,
  measuring in terminal columns or grapheme clusters, with a
  `breakInsideWord` option.
- `DisplayWidth` for terminal width in columns (0 for combining and
  zero-width characters, 1 for narrow, 2 for wide and emoji-presentation
  characters).
- `TextSegmentationBenchmark` executable and a `--quick` mode wired into
  `scripts/check.sh`; throughput recorded in `docs/PERF.md`.
- README API guide with examples verified by `READMEExamplesTests`.
