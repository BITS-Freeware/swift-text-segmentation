# Status

- **Current milestone:** M4 (line breaking) — in progress; LineBreakTest 19329/19346 passing; expected-failures.txt 17 lines
- **Last done:** M4 — LB30b base-char lookback + Unassigned table re-sourced from UnicodeData.txt (Cn = complement of assigned); 30.22 cleared (3 pruned)
- **Last done (prior):** M4 — LB28a dotted-circle fix: leftAKAS looks back past CM/ZWJ to base char; 28.12 cleared (3 pruned)
- **Next step:** M4 — attack 25.15 (2), 25.09 (2), 17.0 (2), 15.3 (2), 5.01 (2), 25.12 (2), 28.13 (1), 25.14 (1), 30.11 (1), 25.13 (1), 9.0 (1)

## M4 diagnostic (current; LB_DIAG=1, first differing gap)

2  25.15
2  25.09
2  17.0
2  15.3
2  5.01
2  25.12
1  28.13
1  25.14
1  30.11
1  25.13
1  9.0

## Log

- 2026-12-10 LB30b base-char lookback + Unassigned re-sourced (UnicodeData.txt): 19326→19329 (3 pruned); 30.22 cleared
- 2026-12-10 LB28a dotted-circle fix: 19323→19326 (3 pruned); 28.12 cleared
- 2026-12-10 LB19/LB19a spec-shape fix: 19312→19323 (11 pruned); 19.01/31.01/19.02 cleared
