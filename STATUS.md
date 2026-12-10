# Status

- **Current milestone:** M4 (line breaking) — in progress; LineBreakTest 19340/19346 passing; expected-failures.txt 6 lines
- **Last done:** M4 — LB5 no break between CR and LF (before hard-break rule); 5.01 cleared (2 pruned)
- **Last done (prior):** M4 — LB17 no-break within B2 SP* × B2 (skip CM/ZWJ, check effective base); 17.0 cleared (2 pruned)
- **Next step:** M4 — attack 15.3 (2), 9.0 (1), 28.13 (1), 25.15 (1), 30.11 (1)

## M4 diagnostic (current; LB_DIAG=1, first differing gap)

2  15.3
1  28.13
1  25.15
1  9.0
1  30.11

## Log

- 2026-12-10 LB5 CR×LF fix: 19338→19340 (2 pruned); 5.01 cleared
- 2026-12-10 LB17 B2-pair fix: 19336→19338 (2 pruned); 17.0 cleared
- 2026-12-10 LB28a dotted-circle fix: 19323→19326 (3 pruned); 28.12 cleared
