# Status

- **Current milestone:** M1 (grapheme clusters) — code done, verification in progress
- **Last done:** M1 grapheme-break implementation (GB1–GB999 incl. GB9c, GB11, GB12/13); harness now passes 853/853 GraphemeBreakTest.txt (was 219/853). expected-failures.txt shrunk 13,909 → 13,275. Cross-check (10,000 seeded random strings) passes against the platform oracle for the rule families where Foundation is a valid oracle (see docs/decisions/0002).
- **Next step:** run scripts/check.sh, commit, push, then verify CI green on the M1 push.
- **Blocked on:** nothing.

## Pass counts (2026-12-06, post-M1)

- GraphemeBreakTest.txt: 853/853
- WordBreakTest.txt: 249/1944 (M0 stub)
- SentenceBreakTest.txt: 377/512 (M0 stub)
- LineBreakTest.txt: 7901/19346 (M0 stub)

## Needs the Maintainer

- Nothing yet.

## Log

- 2026-12-05: M0 local: tables, harness, expected-failures baseline, check.sh, CI workflow; check.sh passes locally; CI green (run 47608137013).
- 2026-12-06: M1 grapheme implementation; 853/853 conformance; cross-check green; expected-failures shrunk.

- **CI note (2026-12-06):** M1 push CI run 47613205187 — macos-latest SUCCEEDED; ubuntu-latest was killed at the `swift build` step (exit 143 / SIGTERM, no compile error; tables regenerated and macOS built identically). Token cannot rerun the failed ubuntu job. Needs maintainer to check the ubuntu-latest runner or re-trigger, or next push to confirm.
- **ubuntu-latest CI kill (2026-12-06, repeated):** Both M1 pushes failed on ubuntu-latest at the `swift build` step (exit 143 / SIGTERM, consistently at step 29/37, ~1.5 min in) with no compile error; tables regenerate identically; macos-latest passes; M0 was green. Token cannot rerun failed jobs. Needs the maintainer to inspect the ubuntu-latest runner or re-trigger, or next push to confirm. Local swift test (M1) green.
