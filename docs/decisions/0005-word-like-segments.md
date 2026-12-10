# Decision 0005: What counts as a word-like segment

## Context

M2 of the roadmap asks for "a helper that yields only word-like segments
(skipping spaces and punctuation)". UAX #29's word boundaries split text
into *words*, but a word boundary does not guarantee the segment is
word-like: it can be a run of spaces, a run of punctuation, an emoji, or
a mix. Consumers that want "the words of the text" — counting, indexing,
highlighting — need a filter on top of the word boundaries.

## Decision

A word segment is **word-like** when any of its scalars is word-building:
its Word_Break value is `AL`, `AHLetter`, `Numeric`, `Katakana`,
`ExtendNumLet`, or `Hebrew_Letter`, **or** its General_Category is
`Ll`, `Lm`, `Lo`, or `Lu`. The Word_Break set is the "word-building"
classes of UAX #29 — the classes a word is made of, as opposed to the
classes that separate or decorate words (`WSegSpace`,
`Regional_Indicator`, emoji, quotes, hyphens, and the punctuation
classes). The General_Category part covers ideographs and other letters
UAX #29 leaves as `Word_Break=Other` (CJK ideographs are the common
case): they are letters, so a segment of them is word-like even though
UAX #29 does not join them into words.

Concretely, a segment qualifies when any of its scalars has
Word_Break ∈ {AL, AHLetter, Numeric, Katakana, ExtendNumLet,
Hebrew_Letter} or General_Category ∈ {Ll, Lm, Lo, Lu}. Segments made
only of spaces, punctuation, emoji, or regional indicators are skipped.

The helper is `TextSegmenter.wordLikeSegments(in:)`, returning a lazy
`WordLikeSegmentSequence` of `Substring`s. It filters the word-boundary
segments of the text.

Alternatives considered:

- *Require every scalar to be word-building.* Rejected: it drops words
  with trailing apostrophes or combining marks attached by the word
  rules, which users expect to keep whole.
- *Use General_Category instead of Word_Break.* Rejected on its own: it
  would drop the UAX #29 word-building classes that are not letters by
  General_Category. Used as an addition, it covers ideographs without a
  second break table.

## Consequences

- The helper is a filter over word segments, so its cost is the cost of
  word segmentation plus a scalar scan per segment.
- "Word-like" is a choice about intent, not a Unicode property; this
  decision records it so tests and the README can cite it.
- Emoji-only segments are not word-like; a consumer that wants them can
  filter word segments itself.