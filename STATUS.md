# Status

- **Current milestone:** M2 (word segmentation) — 1/20 gaps remaining (WB7/WB11 far-char scan fixed)
- **Last done:** M1 grapheme-break implementation (GB1–GB999 incl. GB9c, GB11, GB12/13); harness now passes 853/853 GraphemeBreakTest.txt (was 219/853). expected-failures.txt shrunk 13,909 → 13,275. Cross-check (10,000 seeded random strings) passes against the platform oracle for the rule families where Foundation is a valid oracle (see docs/decisions/0002).
- **Next step:** decide on remaining 1 expected-failure (WB3 SPACE/Extend) and close M2.
- **Blocked on:** nothing.

## Pass counts (2026-12-06, post-M1)

- GraphemeBreakTest.txt: 853/853
- WordBreakTest.txt: 1891/1944 (M2 in progress; 19 known gaps listed with reasons)
- SentenceBreakTest.txt: 377/512 (M0 stub)
- LineBreakTest.txt: 7901/19346 (M0 stub)

## Needs the Maintainer

- Nothing yet.

## Log

- 2026-12-05: M0 local: tables, harness, expected-failures baseline, check.sh, CI workflow; check.sh passes locally; CI green (run 47608137013).
- 2026-12-06: M1 grapheme implementation; 853/853 conformance; cross-check green; expected-failures shrunk.
- 2026-12-06: M2 word implementation: unconditional nearest-significant-char scan (WB6/7/11/12); expected-failures.txt shrunk 13,275 → 12,105; WordBreakTest 1891/1944 (19 known gaps + 2 since-fixed lines removed); check.sh green; pushed 325c70b.
- 2026-12-06: M2 fix — far-char scan in WB7/WB7c/WB11/WB12 now tracks significantIndex; WordBreakTest 1943/1944 (1 remaining expected-failure at line 1206, WSegSpace × Extend edge); expected-failures.txt shrunk further; check.sh green; pushed 41c86b2.

- **CI note (2026-12-06):** M1 push CI run 47613205187 — macos-latest SUCCEEDED; ubuntu-latest was killed at the `swift build` step (exit 143 / SIGTERM, no compile error; tables regenerated and macOS built identically). Token cannot rerun the failed ubuntu job. Needs maintainer to check the ubuntu-latest runner or re-trigger, or next push to confirm.
- **ubuntu-latest CI kill RESOLVED (2026-12-06):** The ubuntu kill did not repeat for the M2 push (47620422606, 47620457307) — both CI runs completed SUCCESS. Earlier M1 failures were transient runner issue.
- **ubuntu-latest CI kill (2026-12-06, repeated):** Both M1 pushes failed on ubuntu-latest at the `swift build` step (exit 143 / SIGTERM, consistently at step 29/37, ~1.5 min in) with no compile error; tables regenerate identically; macos-latest passes; M0 was green. Token cannot rerun failed jobs. Needs the maintainer to inspect the ubuntu-latest runner or re-trigger, or next push to confirm. Local swift test (M1) green.
