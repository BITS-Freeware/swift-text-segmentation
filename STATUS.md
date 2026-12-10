# Status

- **Current milestone:** M8 (close the gaps, 0.2.0). M0 to M7 are done and v0.1.0 is tagged, but a review found gaps; the move to BITS-Freeware waits for M8.
- **Last done:** M8 API — boundaries as String.Index, UTF-16, and UTF-8 offsets over String, Substring, and raw UTF-8 buffers without copying; lazy SegmentSequence; agreement tests on 10,000 seeded strings × 4 kinds and every conformance line; 31 tests green.
- **Last done (prior):** LineBreak.swift split into shared core + 8 rule-group files; generated tables internal string literals (M8a, 296737e).
- **Next step:** M8 word-like segments helper with its decision, then line-break kinds and the mandatory-break wrapper.
- **Blocked on:** Nothing.

## Needs the Maintainer

- Nothing until M8 is done; then the move to BITS-Freeware.

## Log

- 2026-12-10 M8b: new public API — String.Index / UTF-16 / UTF-8 boundary offsets over String, Substring, and raw UTF-8 buffers (read through an iterator, no copy); lazy SegmentSequence for graphemes/words/sentences/lines; APIAgreementTests (10,000 seeded strings × 4 kinds + every conformance line); 31 tests green
- 2026-12-10 M8a: LineBreak.swift (468 lines) split into LineBreak.swift + LineBreakRules{1to8,11to14,15to17,18to19,20to21,22to25,26to28,29to31}.swift, every file <300 lines; generated tables no longer public and emitted as string literals decoded at first use (compiler-memory guard for Linux); conformance unchanged; 29 tests green
- 2026-12-10 M7: README API guide (grapheme/word/sentence/line/wrap/width) with examples verified by READMEExamplesTests; CHANGELOG.md; tag v0.1.0 on c956873 (CI green macOS + Ubuntu); all milestones done
- 2026-12-10 M6: TextSegmentationBenchmark executable (grapheme/word/sentence/line/wrap, --quick 262 KB wired into check.sh); fixed O(n²) sentence (SB8 forward walk + left-adj scan → precomputed arrays) and O(n²) wrap (remaining-width rescan → suffix sum); all APIs linear; docs/PERF.md
- 2026-12-10 M5: DisplayWidth (0/1/2 classes) + LineWrapper (greedy over line-break opportunities, columns or clusters, breakInsideWord); 19 tests green