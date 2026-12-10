# Status

- **Current milestone:** M8 (close the gaps, 0.2.0). M0 to M7 are done and v0.1.0 is tagged, but a review found gaps; the move to BITS-Freeware waits for M8.
- **Last done:** M7 — README API guide with examples verified by READMEExamplesTests, CHANGELOG.md, tag v0.1.0 on c956873 (CI green on macOS and Ubuntu)
- **Last done (prior):** M6 — benchmark executable + quick mode in check.sh; two O(n²) fixes; docs/PERF.md
- **Next step:** M8, as `ROADMAP.md` lists it, starting with the API from Fixed choices.

## Needs the Maintainer

- Nothing until M8 is done; then the move to BITS-Freeware.

## M4 diagnostic (final; all clear)

0  28.13
0  25.15
0  9.0
0  30.11

## Log

- 2026-12-10 M7: README API guide (grapheme/word/sentence/line/wrap/width) with examples verified by READMEExamplesTests; CHANGELOG.md; tag v0.1.0 on c956873 (CI green macOS + Ubuntu); all milestones done
- 2026-12-10 M6: TextSegmentationBenchmark executable (grapheme/word/sentence/line/wrap, --quick 262 KB wired into check.sh); fixed O(n²) sentence (SB8 forward walk + left-adj scan → precomputed arrays) and O(n²) wrap (remaining-width rescan → suffix sum); all APIs linear; docs/PERF.md
- 2026-12-10 M5: DisplayWidth (0/1/2 classes) + LineWrapper (greedy over line-break opportunities, columns or clusters, breakInsideWord); 19 tests green
- 2026-12-10 LB25 `NU (SY|IS)* × NU` + LB28a `VI CM*` (9.1): 19345→19346 (2 pruned); 25.15 + 28.13 cleared; M4 done
- 2026-12-10 LB9 no-break (check only j, walk to base) + LB30a RI count past CM/ZWJ: 19342→19345 (3 pruned); 9.0 + 30.11 cleared
- 2026-12-10 LB13/LB15d IS fix: 19340→19342 (2 pruned); 15.3 cleared
