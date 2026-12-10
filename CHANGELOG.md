# Changelog

All notable changes to this project are documented here.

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
