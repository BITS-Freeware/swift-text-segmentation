# Status

- **Current milestone:** M4 (line breaking) — in progress; LineBreakTest 19271/19346 passing; expected-failures.txt 75 lines
- **Last done:** M4 — LB20a word-initial hyphen fix (walk starts at i-1 so sot matches; added right-side (AL|HL) requirement); 18 lines pruned; check.sh green
- **Last done (prior):** M4 — LB26 narrowed to spec's 3 pairs + LB25 numeric-run lookback fixed; 52 pruned; check.sh green
- **Next step:** M4 — attack 20.1 (24 remaining), 8.0 (9), 19.01 (5), 25.05/25.06 (4 each), 31.01 (4)

## M4 diagnostic (current; LB_DIAG=1, first differing gap)

24  20.1
9  8.0
5  19.01
4  25.06
4  25.05
4  31.01
3  28.12
3  30.22
2  19.02
2  5.01
2  25.15
2  15.3
2  25.09
2  25.12
2  17.0
1  25.14
1  30.11
1  28.13
1  9.0
1  25.13

## Log

- 2026-12-09 LB20a word-initial hyphen fix: 19253→19271 (18 pruned); 20.1 42→24
- 2026-12-09 LB26 spec-shape + LB25 lookback fix: 19201→19253 (52 pruned); 31.01 43→4
- 2026-12-09 LB8a raw-ZWJ fix: 23 pruned
- 2026-12-09 LB19 spec-shape: 288 pruned
