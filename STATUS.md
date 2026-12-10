# Status

- **Current milestone:** M4 (line breaking) — in progress; LineBreakTest 19336/19346 passing; expected-failures.txt 10 lines
- **Last done:** M4 — LB25 numeric rules use effective classes (CM inherits base per LB9); 25.09/25.12 cleared (7 pruned)
- **Last done (prior):** M4 — LB30b base-char lookback + Unassigned table re-sourced from UnicodeData.txt (Cn = complement of assigned); 30.22 cleared (3 pruned)
- **Next step:** M4 — attack 5.01 (2), 17.0 (2), 15.3 (2), 9.0 (1), 28.13 (1), 25.15 (1), 30.11 (1)

## M4 diagnostic (current; LB_DIAG=1, first differing gap)

2  5.01
2  17.0
2  15.3
1  9.0
1  28.13
1  25.15
1  30.11

## Log

- 2026-12-10 LB25 effective-class fix: 19329→19336 (7 pruned); 25.09/25.12 cleared
- 2026-12-10 LB30b base-char lookback + Unassigned re-sourced (UnicodeData.txt): 19326→19329 (3 pruned); 30.22 cleared
- 2026-12-10 LB28a dotted-circle fix: 19323→19326 (3 pruned); 28.12 cleared
