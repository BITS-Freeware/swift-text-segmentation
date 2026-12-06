# Status

- **Current milestone:** M0 (nearly done: CI verification pending)
- **Last done:** M0 local: package skeleton, table generator (7 generated tables, Unicode 18.0.0), conformance harness, expected-failures.txt (13909 lines), check.sh, ci.yml, SOURCE.md, decision 0001.
- **Next step:** verify CI green on the M0 push, then start M1 (grapheme clusters).
- **Blocked on:** nothing.

## Starting pass counts (M0 stub, 2026-12-05)

- GraphemeBreakTest.txt: 219/853
- WordBreakTest.txt: 249/1944
- SentenceBreakTest.txt: 377/512
- LineBreakTest.txt: 7901/19346

## Needs the Maintainer

- Nothing yet.

## Log

- 2026-12-06: repository set up with README, AGENTS, ROADMAP and STATUS.
- 2026-12-05: M0 local: tables, harness, expected-failures baseline, check.sh, CI workflow; check.sh passes locally.
