# Status

- **Current milestone:** M8 (close the gaps, 0.2.0). M0 to M7 are done and v0.1.0 is tagged, but a review found gaps; the move to BITS-Freeware waits for M8.
- **Last done:** LineBreak.swift split into shared core + 8 rule-group files (all <300 lines); generated tables made internal and emitted as string literals decoded at first use; conformance still 853/1944/512/19346.
- **Last done (prior):** M7 — README API guide with examples verified by READMEExamplesTests, CHANGELOG.md, tag v0.1.0 on c956873 (CI green on macOS and Ubuntu)
- **Next step:** M8 API bullet — String.Index/UTF-8/UTF-16 boundary reporting over String, Substring, and UTF-8 buffers without copying, plus segment sequences; then agreement tests.
- **Blocked on:** Nothing.

## Needs the Maintainer

- Nothing until M8 is done; then the move to BITS-Freeware.

## Log

- 2026-12-10 M8a: LineBreak.swift (468 lines) split into LineBreak.swift + LineBreakRules{1to8,11to14,15to17,18to19,20to21,22to25,26to28,29to31}.swift, every file <300 lines; generated tables no longer public and emitted as string literals decoded at first use (compiler-memory guard for Linux); conformance unchanged; 29 tests green
- 2026-12-10 M7: README API guide (grapheme/word/sentence/line/wrap/width) with examples verified by READMEExamplesTests; CHANGELOG.md; tag v0.1.0 on c956873 (CI green macOS + Ubuntu); all milestones done
- 2026-12-10 M6: TextSegmentationBenchmark executable (grapheme/word/sentence/line/wrap, --quick 262 KB wired into check.sh); fixed O(n²) sentence (SB8 forward walk + left-adj scan → precomputed arrays) and O(n²) wrap (remaining-width rescan → suffix sum); all APIs linear; docs/PERF.md
- 2026-12-10 M5: DisplayWidth (0/1/2 classes) + LineWrapper (greedy over line-break opportunities, columns or clusters, breakInsideWord); 19 tests green