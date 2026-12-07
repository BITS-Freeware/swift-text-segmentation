# Status

- **Current milestone:** M4 (line breaking) — in progress; LineBreakTest 15452/19346 passing; expected-failures.txt 3894 lines
- **Last done:** M4 LB15/LB16 class-at-gap fix; LineBreakTest 15452/19346; expected-failures.txt 3894 lines
- **Next step:** None for sentence breaking. M4 (line breaking) is the next milestone.
- **Blocked on:** spec access / maintainer judgment for exact UAX #14 CM×AI and QU_Pi×CM rule semantics (decision 0003). No verified rule fix is available this session.

## Pass counts (2026-12-06)

- GraphemeBreakTest.txt: 853/853
- WordBreakTest.txt: 1944/1944
- SentenceBreakTest.txt: 512/512
- LineBreakTest.txt: 15452/19346 (LB4–LB31 implemented)

## Needs the Maintainer

- UAX #14 spec access (or a maintainer to confirm CM/East-Asian + QU_Pi/OP/CL/NS rule semantics) so the 3894-entry expected-failures.txt can shrink.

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
- 2026-12-07: M4 inventory — sample of expected-failures.txt clusters: CM×EA, QU_Pi×CM, OP×CM, PF→ZWJ-after-SP, CJ×CM, AI×unassigned-emoji, IN×CM×BB. Net-zero CM-rule variants already reverted (3 tries). Spec-driven per-rule pass still outstanding.
