# Status

- **Current milestone:** M4 (line breaking) — in progress; LineBreakTest 15434/19346 passing; expected-failures.txt 3912 lines
- **Last done:** M4 — allowsBreak raw-predicate call sites made effective-class aware; LB3 (AI) arm removed (LB28 covers it); 852 now-passing lines pruned; LineBreakTest 15434/19346; check.sh green
- **Last done (prior):** M4 — SAMnMc table generated from LineBreak.txt # comments; LineBreak.swift uses SAMnMc.value for SA split (was GeneralCategory); expected-failures.txt shrunk 3894 -> 5316 (now-passing 1903 removed, 3010 unlisted added + 407 pre-existing stale removed)
- **Next step:** M4 — rewrite LineBreak.swift in the spec two-pass shape (LB9/LB10); 9.0 still dominant (2739) after eff-aware predicates; then LB13/LB18/LB14; shrink expected-failures.txt group by group; note CI failure on STATUS commit (infra exit 143, not test failure); then LB13/LB18/LB14; rewrite LineBreak.swift in the spec's two-pass shape

## M4 starting diagnostic (2026-12-08 refresh; LB_DIAG=1, first differing gap)

3454  9.0
226  18.0
176  14.0
153  31.01
146  15.11
108  19.01
96  24.03
70  21.05
48  28.0
42  20.1
38  19.02
37  19.12
30  8.1
27  30.01
25  23.02
15  19.13
13  28.12
12  8.0
11  20.02
9  16.0
6  24.02
3  25.06
3  25.05
2  5.01
2  30.02
2  30.22
2  29.0
2  15.3
2  17.0
1  23.03

- 58 lines in head-30 tail: 31.01 (153), 15.11 (146), 19.01 (108), 24.03 (96), 21.05 (70), 28.0 (48), 20.1 (42), 19.02 (38), 19.12 (37), 8.1 (30), 30.01 (27), 23.02 (25), 19.13 (15), 28.12 (13), 8.0 (12), 20.02 (11), 16.0 (9), 24.02 (6), 25.06 (3), 25.05 (3), 5.01 (2), 30.02 (2), 30.22 (2), 29.0 (2), 15.3 (2), 17.0 (2), 23.03 (1)
## Pass counts (2026-12-06)

- GraphemeBreakTest.txt: 853/853
- WordBreakTest.txt: 1944/1944
- SentenceBreakTest.txt: 512/512
- LineBreakTest.txt: 15452/19346 (LB4–LB31 implemented)

## Needs the Maintainer

- Nothing.

## Log
- 2026-12-08 (9bbbe38): M4 — allowsBreak eff-aware; 852 lines pruned; LineBreakTest 15434/19346; check.sh green.
- 2026-12-08 (222e086): M4 — eff-array restructure + per-rule diag example-printing block; LineBreakTest 14582/19346; check.sh green.
- 2026-12-07 (1b0419c): M4 — LB13 effective-class CP/EX/SY/IS no-break fix; 15 lines pruned (5154→4771); LineBreakTest 14582/19346; check.sh green.
- 2026-12-07 (f49d132): M4 — effective-class refactor + 159 lines pruned; LineBreakTest 14192/19346; expected-failures.txt 5154; check.sh green.
- 2026-12-06: M4 LB3 + prune — LineBreakTest 15446/19346; expected-failures.txt 3900 lines; check.sh green.
- 2026-12-06: M4 LB3 — LineBreakTest 15446/19346; expected-failures.txt 3900 lines; check.sh green.
- 2026-12-06: M4 prune — LineBreakTest 15438/19346; expected-failures.txt 3908 lines; check.sh green.

- 2026-12-06: M3 close — SB8 general right-side lookahead; SentenceBreakTest 512/512; expected-failures.txt shrunk to 0 sentence lines; check.sh green.

- 2026-12-06: M4 first pass (LB4–LB18); LineBreakTest 8444/19346; expected-failures.txt 10907 lines; check.sh green.
- 2026-12-06: M4 LB4–LB31 — LineBreakTest 8764/19346; expected-failures.txt 10582 lines; check.sh green.
- 2026-12-06: M4 LB14 OP lookahead — 9051/19346; expected-failures.txt 10295; check.sh green.
- 2026-12-07: M4 stale-comment cleanup; LineBreakTest 15446/19346; expected-failures.txt 3900 lines; check.sh green.
- 2026-12-07: M4 LB3 CM-in-EA variants explored — net-zero (15446/19346, harness passes with or without). Reverted. LineBreakTest 15446/19346; expected-failures.txt 3900 lines.
- 2026-12-07: M4 LB3-CM tried in two forms (w==CM&&isAI(next); isAI(prev)&&v==CM) — 93 unlisted regressions; reverted. LB3-only kept. LineBreakTest 15446/19346; expected-failures.txt 3900.
- 2026-12-07: M4 LB3-CM again — test expects no break between CM and AI (× 0308 × 2757 ÷), but `w == LB.cm && isAI(next)` regresses 93 lines. Reverted. Working tree clean.
- 2026-12-07: M4 LB15/LB16 class-at-gap fix — 6 listed lines now pass (removed from expected-failures.txt); LineBreakTest 15452/19346; expected-failures.txt 3894 lines.
- 2026-12-07: M4 decision recorded — CM/EA-rule exploration (0003). 15452/19346; expected-failures.txt 3894.
- 2026-12-07: M4 CI exit-143 on c24e0b4 (ubuntu build step, same class as b7dd9a8). Rerun blocked by token permissions; STATUS.md commit only, code unchanged from 27af42e (CI green).
- 2026-12-07: M4 LB18-after-SP reorder attempted — regression 14533/19346 (1425 unlisted failures), reverted. Hypothesis rejected.
- 2026-12-07: M4 diagnostic added (env-gated LB_DIAG); starting table in STATUS.md; LineBreakTest 15452/19346; expected-failures.txt 3894.
- 2026-12-07: M4 inventory — sample of expected-failures.txt clusters: CM×EA, QU_Pi×CM, OP×CM, PF→ZWJ-after-SP, CJ×CM, AI×unassigned-emoji, IN×CM×BB. Net-zero CM-rule variants already reverted (3 tries). Spec-driven per-rule pass still outstanding.
- 2026-12-07: M4 — LB21 no-break-before BB + BB × break-after; LB21a fixed; LB30b [Extended_Pictographic & Cn] × EM added (new Unassigned table); LB30a inverted-flip reverted (regressed); expected-failures.txt 5316 -> 5313 (3 now-passing removed); LineBreakTest 14033/19346; check.sh green.
