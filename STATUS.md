# Status

- **Current milestone:** M8 done. All milestones complete; v0.2.0 tagged. The repository now lives at BITS-Freeware/swift-text-segmentation.
- **Last done:** M8 — API (String.Index/UTF-8/UTF-16 over String, Substring, UTF-8 buffers, no copy; segment sequences), word-like helper + decision 0005, line-break kinds + mandatory-break wrapper, per-rule tests (GB/WB/SB/LB), internal tables, release PERF + scaling check, LineBreak split; CHANGELOG 0.2.0, README verified; tag v0.2.0 on bf095e4 (CI green macOS + Ubuntu).
- **Next step:** none planned. Bug reports and fixes come in by issue and pull request.
- **Blocked on:** Nothing.

## Needs the Maintainer

- Nothing.

## Log

- 2026-12-11: moved to BITS-Freeware/swift-text-segmentation; README gains an Install section

- 2026-12-10 M8f: tag v0.2.0 pushed on bf095e4 (CI green macOS + Ubuntu); M8 done — all roadmap milestones complete
- 2026-12-10 M8d: CHANGELOG 0.2.0 entry; README rewritten for the new API (indices, utf8/utf16 offsets, buffers, segments, word-like, break kinds, mandatory wrap) with every example verified by READMEExamplesTests; 149 tests green
- 2026-12-10 M8e: release-build PERF.md numbers (10 MB + 1 MB/4 MB scaling ratios); --scaling wired into check.sh; fixed O(n²) in line-break kind lookup and the wrapper's mandatory scan (wrap 446 s → 1.3 s on 262 KB Debug)
- 2026-12-10 M8c: word-like segments helper + decision 0005 (GeneralCategory table added, First/Last expanded); line-break kinds (mandatory after BK/CR/LF/NL/CRLF by LB4/LB5, allowed otherwise); wrapper ends a line at every mandatory break; per-rule tests GB1-999, WB1-999, SB1-998, LB1-31 + LB8a/15a-d/20a/21a/b/28a/30a/b; 144 tests green
- 2026-12-10 M8b: new public API — String.Index / UTF-16 / UTF-8 boundary offsets over String, Substring, and raw UTF-8 buffers (read through an iterator, no copy); lazy SegmentSequence for graphemes/words/sentences/lines; APIAgreementTests (10,000 seeded strings × 4 kinds + every conformance line); 31 tests green
- 2026-12-10 M8a: LineBreak.swift (468 lines) split into LineBreak.swift + LineBreakRules{1to8,11to14,15to17,18to19,20to21,22to25,26to28,29to31}.swift, every file <300 lines; generated tables no longer public and emitted as string literals decoded at first use (compiler-memory guard for Linux); conformance unchanged; 29 tests green
- 2026-12-10 M7: README API guide (grapheme/word/sentence/line/wrap/width) with examples verified by READMEExamplesTests; CHANGELOG.md; tag v0.1.0 on c956873 (CI green macOS + Ubuntu); all milestones done
- 2026-12-10 M6: TextSegmentationBenchmark executable (grapheme/word/sentence/line/wrap, --quick 262 KB wired into check.sh); fixed O(n²) sentence (SB8 forward walk + left-adj scan → precomputed arrays) and O(n²) wrap (remaining-width rescan → suffix sum); all APIs linear; docs/PERF.md
- 2026-12-10 M5: DisplayWidth (0/1/2 classes) + LineWrapper (greedy over line-break opportunities, columns or clusters, breakInsideWord); 19 tests green