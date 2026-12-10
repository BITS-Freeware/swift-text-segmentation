# Status

- **Current milestone:** M4 (line breaking) — in progress; LineBreakTest 19342/19346 passing; expected-failures.txt 4 lines
- **Last done:** M4 — LB13 excludes IS; LB15d no-break before IS; 15.3 cleared (2 pruned)
- **Last done (prior):** M4 — LB5 no break between CR and LF (before hard-break rule); 5.01 cleared (2 pruned)
- **Next step:** M4 — attack 9.0 (1), 28.13 (1), 25.15 (1), 30.11 (1)

## M4 diagnostic (current; LB_DIAG=1, first differing gap)

1  28.13
1  25.15
1  9.0
1  30.11

## Log

- 2026-12-10 LB13/LB15d IS fix: 19340→19342 (2 pruned); 15.3 cleared
- 2026-12-10 LB5 CR×LF fix: 19338→19340 (2 pruned); 5.01 cleared
- 2026-12-10 LB28a dotted-circle fix: 19323→19326 (3 pruned); 28.12 cleared
