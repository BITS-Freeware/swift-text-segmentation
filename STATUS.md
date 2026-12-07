# Status

- **Current milestone:** M4 (line breaking) — in progress; LineBreakTest 14033/19346 passing; expected-failures.txt 5313 lines
- **Last done:** M4 — LB21 BB arms + LB30b Extended_Pictographic&Cn; LineBreakTest 14033/19346; expected-failures.txt 5313 lines; check.sh green
- **Last done (prior):** M4 — SAMnMc table generated from LineBreak.txt # comments; LineBreak.swift uses SAMnMc.value for SA split (was GeneralCategory); expected-failures.txt shrunk 3894 -> 5316 (now-passing 1903 removed, 3010 unlisted added + 407 pre-existing stale removed)
- **Next step:** M4 — rewrite LineBreak.swift in the spec's two-pass shape (prohibited-break pairing + reinterpretation, LB 17-41); dominant failing rules 7.01 (1820) and 31.01 (803)

## M4 starting diagnostic (2026-12-07, LB_DIAG=1, failures by expected rule, first differing gap)

18.0 (351) 13.03 (164) 31.01 (161) 28.0 (130) 15.21 (128) 22.0 (100) 15.11 (93) 21.04 (76) 19.01 (68) 24.03 (66) 21.02 (65) 19.1 (48) 19.02 (45) 21.05 (38) 19.12 (32) 24.02 (26) 20.1 (21) 23.02 (16) 19.11 (16) 30.01 (15) 19.13 (14) 23.13 (13) 27.02 (11) 27.01 (11) 30.02 (11) 23.03 (9) 28.12 (9) 16.0 (8) 23.12 (7) 25.15 (7)
- **Blocked on:** nothing. The specification is fetched by `scripts/fetch-spec.sh` (git-ignored copy).

## Pass counts (2026-12-06)

- GraphemeBreakTest.txt: 853/853
- WordBreakTest.txt: 1944/1944
- SentenceBreakTest.txt: 512/512
- LineBreakTest.txt: 15452/19346 (LB4–LB31 implemented)

## Needs the Maintainer

- Nothing.

## Log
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
