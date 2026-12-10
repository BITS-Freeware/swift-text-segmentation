# 0004 — LB19 and the spec-shape rewrite

## Context

The current `LineBreak.swift` (429 lines) is a sequential if-chain that decides each
break from the previous and next character. It does not follow UAX #14's rule ordering.
The spec's model is: resolve classes (LB1), apply LB4–LB8a, then LB9 (sequence-level CM/ZWJ
attachment), LB10, then LB11–LB31 in order with the first match deciding.

The diagnostic (2026-12-10) shows the largest remaining groups are 19.01 (5), 31.01 (4),
30.22 (3), 28.12 (3), and several 2-line groups. The 19.01 group is the quotation cluster.

## What was tried

Swapping the LB19 conditions to match the spec's literal text
(`× [QU - Pi]` and `[QU - Pf] ×`) made 157 previously-passing lines fail. The cause:
LB19 applies only to *unresolved* quotation marks, and the spec's rule ordering means
earlier rules (LB15a/b, LB18) take precedence in cases the current if-chain handles
differently. The current if-chain's LB19 conditions are swapped relative to the spec's
literal text, but the swap is not a safe fix because the "unresolved" qualifier and the
rule ordering are not modeled.

## Decision

Do not patch LB19 in the current if-chain. Instead, execute roadmap step 3: rewrite
`LineBreak.swift` in the specification's own shape, in small files under 400 lines each.
The rewrite must:

1. Resolve classes first (LB1): AI/SG/XX → AL; SA → CM (Mn/Mc) or AL; CJ → NS.
2. Apply LB4–LB8a.
3. Apply LB9 at the sequence level: a base followed by CM/ZWJ takes the base's class;
   later rules skip the attached marks.
4. Apply LB10: remaining CM/ZWJ → AL.
5. Apply LB11–LB31 in order, first match deciding. Rules with `SP*` (LB14–LB17) look back
   over spaces. Rules naming East Asian Width, General_Category, or Extended_Pictographic
   read those from the generated tables.

Keep the old file only until the new one passes more lines (currently 19312/19346).

## Consequences

- The rewrite is a large restructure; it will be done in small steps, each verified
  against the conformance harness.
- The 19.01 quotation cluster and the 31.01/30.22/28.12 groups are expected to clear as
  the rule ordering is corrected.
- The per-rule diagnostic (`LB_DIAG=1`) is the guide: fix the largest group, rerun, prune
  `expected-failures.txt`.
