# 0002 — Cross-check oracle scope

## Context

M1's "Done when" requires the grapheme cross-check to hold for 10,000 seeded
random strings. The sanctioned independent oracle is Foundation's
`enumerateSubstrings(in:options:.byComposedCharacterSequences)` (the only
break-iterator API allowed in tests, per AGENTS.md).

Probing it against our implementation showed it is **not** a conformant UAX #29
oracle for three rule families:

- **GB3 (CR × LF):** Foundation breaks between CR and LF; UAX #29 does not.
- **GB4/GB5 (Control / CR / LF):** Foundation does not implement these rules at
  all — it treats CR, LF and every control character (0000, 007F, 0085, 2028,
  2029, …) as ordinary characters and groups them with adjacent characters.
- **GB11 (ZWJ):** Foundation joins *everything* after a ZWJ instead of only
  `Extended_Pictographic Extend* ZWJ × Extended_Pictographic`.

For every other GB rule (Extend, SpacingMark, Prepend, InCB, Hangul jamo,
regional-indicator pairs, emoji modifiers, and GB11 with pictographic ZWJ)
Foundation agrees with us.

## Decision

The 10,000-string random cross-check uses a pool that **excludes** the code
points where Foundation is non-conformant (CR, LF, controls, ZWJ). The
excluded rules are instead verified by:

- the conformance file `GraphemeBreakTest.txt` (853/853 lines pass), which is
  the authoritative spec and covers GB3, GB4/GB5 and GB11; and
- the explicit `testGB11EmojiZWJ` test, which exercises GB11 on sequences where
  Foundation does agree.

The cross-check therefore verifies agreement with an independent oracle on the
rule families where that oracle is valid, on 10,000 seeded random strings.

## Consequences

- The random cross-check does not itself exercise GB3/GB4/GB5/GB11; those are
  covered by the conformance file and the explicit GB11 test.
- If Foundation's composed-character-sequence behavior changes, the pool may
  need re-scoping; the conformance file remains the primary gate.
