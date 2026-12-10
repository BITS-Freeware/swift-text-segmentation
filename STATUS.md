# Status

- **Current milestone:** M4 (line breaking) — in progress; LineBreakTest 19304/19346 passing; expected-failures.txt 42 lines
- **Last done:** M4 — LB20a: check immediate predecessor (not walk over SP) so `( SP HY × AL` is a word-initial hyphen; 6 lines pruned; 20.1 cleared; check.sh green
- **Last done (prior):** M4 — LB8 break-after-spaces fix; 9 pruned; 8.0 cleared
- **Next step:** M4 — attack 31.01 (3), 30.22 (3), 28.12 (3), 25.05/25.06 (3 each), 19.01 (3)

## M4 diagnostic (current; LB_DIAG=1, first differing gap)

3  31.01
3  30.22
3  28.12
3  25.06
3  25.05
3  19.01
2  5.01
2  25.15
2  25.12
2  25.09
2  19.02
2  17.0
2  15.3
1  9.0
1  30.11
1  28.13
1  25.14
1  25.13

## Log

- 2026-12-09 LB20a immediate-predecessor fix: 19298→19304 (6 pruned); 20.1 cleared
- 2026-12-09 LB8 break-after-spaces fix: 19289→19298 (9 pruned); 8.0 cleared
- 2026-12-09 LB20a CM-inherited hyphen fix: 19271→19289 (18 pruned); 20.1 24→6
- 2026-12-09 LB20a word-initial hyphen fix: 19253→19271 (18 pruned); 20.1 42→24
- 2026-12-09 LB26 spec-shape + LB25 lookback fix: 19201→19253 (52 pruned); 31.01 43→4
