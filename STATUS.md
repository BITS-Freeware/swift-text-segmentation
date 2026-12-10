# Status

- **Current milestone:** M6 (performance benchmark) — in progress
- **Last done:** M6 — benchmark executable + quick mode in check.sh; fixed two O(n²) hot spots (sentence SB8/left-adj scan, wrap remaining-width scan); docs/PERF.md written
- **Last done (prior):** M5 — DisplayWidth + LineWrapper; 19 unit tests green
- **Next step:** M6 — commit + push; then M7 (docs + v0.1.0)

## M4 diagnostic (final; all clear)

0  28.13
0  25.15
0  9.0
0  30.11

## Log

- 2026-12-10 M6: TextSegmentationBenchmark executable (grapheme/word/sentence/line/wrap, --quick 262 KB wired into check.sh); fixed O(n²) sentence (SB8 forward walk + left-adj scan → precomputed arrays) and O(n²) wrap (remaining-width rescan → suffix sum); all APIs linear; docs/PERF.md
- 2026-12-10 M5: DisplayWidth (0/1/2 classes) + LineWrapper (greedy over line-break opportunities, columns or clusters, breakInsideWord); 19 tests green
- 2026-12-10 LB25 `NU (SY|IS)* × NU` + LB28a `VI CM*` (9.1): 19345→19346 (2 pruned); 25.15 + 28.13 cleared; M4 done
- 2026-12-10 LB9 no-break (check only j, walk to base) + LB30a RI count past CM/ZWJ: 19342→19345 (3 pruned); 9.0 + 30.11 cleared
- 2026-12-10 LB13/LB15d IS fix: 19340→19342 (2 pruned); 15.3 cleared
