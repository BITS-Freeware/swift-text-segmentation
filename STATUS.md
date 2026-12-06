# Status

- **Current milestone:** M3 (sentence segmentation) — 512/512
- **Last done:** M3 close — SB8 right-side lookahead rewrite (walk forward from gap, fire on Lower only); all 512/512 sentence-break lines pass; expected-failures.txt shrunk to 0 sentence lines (confirmed empty for SentenceBreakTest.txt). Line/Grapheme/Word unchanged (853/853, 1944/1944, Line 7901/19346).
- **Next step:** None for sentence breaking. M4 (line breaking) is the next milestone.
- **Blocked on:** nothing.

## Pass counts (2026-12-06)

- GraphemeBreakTest.txt: 853/853
- WordBreakTest.txt: 1944/1944
- SentenceBreakTest.txt: 512/512
- LineBreakTest.txt: 7901/19346 (M0 stub)

## Needs the Maintainer

- Nothing yet.

## Log

- 2026-12-06: M3 close — SB8 general right-side lookahead; SentenceBreakTest 512/512; expected-failures.txt shrunk to 0 sentence lines; check.sh green.
