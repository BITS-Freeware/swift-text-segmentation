# Status

- **Current milestone:** M3 (sentence segmentation) — 456/512
- **Last done:** M3 sentence implementation; 456/512 (56 expected-failures remaining) (GB1–GB999 incl. GB9c, GB11, GB12/13); harness now passes 853/853 GraphemeBreakTest.txt (was 219/853). expected-failures.txt shrunk 13,909 → 13,275. Cross-check (10,000 seeded random strings) passes against the platform oracle for the rule families where Foundation is a valid oracle (see docs/decisions/0002).
- **Next step:** Close the remaining 80 sentence-break failures (SB8/SB8a/SB998 coverage).
- **Blocked on:** nothing.

## Pass counts (2026-12-06, post-M2)

- GraphemeBreakTest.txt: 853/853
- WordBreakTest.txt: 1944/1944
- SentenceBreakTest.txt: 456/512
- LineBreakTest.txt: 7901/19346 (M0 stub)

## Needs the Maintainer

- Nothing yet.

## Log

- 2026-12-05: M0 local: tables, harness, expected-failures baseline, check.sh, CI workflow; check.sh passes locally; CI green (run 47608137013).
- 2026-12-06: M1 grapheme implementation; 853/853 conformance; cross-check green; expected-failures shrunk.
- 2026-12-06: M2 word implementation: unconditional nearest-significant-char scan (WB6/7/11/12); expected-failures.txt shrunk 13,275 → 12,105; WordBreakTest 1891/1944 (19 known gaps + 2 since-fixed lines removed); check.sh green; pushed 325c70b.
- 2026-12-06: M2 fix — far-char scan in WB7/WB7c/WB11/WB12 now tracks significantIndex; WordBreakTest 1943/1944 (1 remaining expected-failure at line 1206, WSegSpace × Extend edge); expected-failures.txt shrunk further; check.sh green; pushed 41c86b2.
- 2026-12-06: M2 close — WB3d no-break now requires no ignored char between Spaces; WordBreakTest 1944/1944; expected-failures.txt clean for WordBreak; pushed c15cd49.
- 2026-12-06: M3 fix pass — removed now-passing lines (81→56); SentenceBreakTest 456/512; git 018c842
- 2026-12-06: M3 fix pass — SB998 true-at-end and SB8/SB8a rewrite; SentenceBreakTest 377 → 432/512; expected-failures shrunk 300 lines (300 now-passing lines removed); check.sh green.
