# 0003 — M4 CM/East-Asian rule exploration

Context: LineBreakTest.txt lines in expected-failures.txt cluster around CM×AI-EastAsian (e.g. `× 1B05 × 0308 ÷ 2757 ÷`, line 581). UAX #14 LB3-A/B semantics are ambiguous here: some test lines expect a break between CM and an AI-EastAsian continuation (e.g. prepended/preposing oblique), others expect no break.

Decision: leave the LB3 code as `isAI(prev) && isAI(next) → false` plus LB9 `v == cm → false` (unchanged). Do NOT add CM-in-EA no-break rules (three explored variants — `w==cm && isAI(next) → false`, `isAI(prev) && v==cm → false`, and the LB18-after-SP reorder — each produced net-zero or worse). The failing CM/EA/ZWJ/OP/QU/CL/NS cluster is a spec-ambiguity-adjacent rework that harness-gates poorly, so it stays in expected-failures.txt rather than being fake-fixed.

Consequences: line count 15452/19346; expected-failures.txt 3894. Spec-driven rework must be a dedicated unit, not a one-off patch.
