# Status

- **Current milestone:** M4 (line breaking) — in progress; LineBreakTest 19253/19346 passing; expected-failures.txt 93 lines
- **Last done:** M4 — LB26 narrowed to spec's 3 pairs (JL×(JL|JV|H2|H3); (JV|H2)×(JV|JT); (JT|H3)×JT) so H2×H2/H2×H3/H3×H3 fall to LB31; LB25 numeric-run lookback fixed (start at pos-1); 52 lines pruned; check.sh green
- **Last done (prior):** M4 — LB8a raw-ZWJ effective-class fix (23 lines pruned); check.sh green
- **Next step:** M4 — attack 20.1 (42), 8.0 (9), 19.01 (5), 25.05/25.06 (4 each), 31.01 (4)

## M4 diagnostic (current; LB_DIAG=1, first differing gap)

42  20.1
9  8.0
5  19.01
4  25.05
4  25.06
4  31.01
3  28.12
3  30.22
2  25.12
2  5.01
2  25.09
2  17.0
2  15.3
2  25.15
2  19.02
1  25.14
1  25.13
1  9.0
1  28.13
1  30.11

## Log

- 2026-12-09 LB26 spec-shape + LB25 lookback fix: 19201→19253 (52 pruned); 31.01 43→4
- 2026-12-09 LB8a raw-ZWJ fix: 23 pruned
- 2026-12-09 LB19 spec-shape: 288 pruned
