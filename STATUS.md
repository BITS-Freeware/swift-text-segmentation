# Status

- **Current milestone:** M4 (line breaking) — in progress; LineBreakTest 19338/19346 passing; expected-failures.txt 8 lines
- **Last done:** M4 — LB17 no-break within B2 SP* × B2 (skip CM/ZWJ, check effective base); 17.0 cleared (2 pruned)
- **Last done (prior):** M4 — LB25 numeric rules use effective classes (CM inherits base per LB9); 25.09/25.12 cleared (7 pruned)
- **Next step:** M4 — attack 5.01 (2), 15.3 (2), 9.0 (1), 28.13 (1), 25.15 (1), 30.11 (1)

## M4 diagnostic (current; LB_DIAG=1, first differing gap)

2  15.3
2  5.01
1  25.15
1  30.11
1  9.0
1  28.13

## Log

- 2026-12-10 LB17 B2-pair fix: 19336→19338 (2 pruned); 17.0 cleared
- 2026-12-10 LB25 effective-class fix: 19329→19336 (7 pruned); 25.09/25.12 cleared
- 2026-12-10 LB28a dotted-circle fix: 19323→19326 (3 pruned); 28.12 cleared
