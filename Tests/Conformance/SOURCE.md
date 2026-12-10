# Conformance Data Sources

All files in this directory are from the Unicode Consortium, Unicode
18.0.0 (the version pinned for this project, see docs/decisions/0001).

## Test files

| File | Source |
|------|--------|
| GraphemeBreakTest.txt | https://www.unicode.org/Public/18.0.0/ucd/auxiliary/GraphemeBreakTest.txt |
| WordBreakTest.txt | https://www.unicode.org/Public/18.0.0/ucd/auxiliary/WordBreakTest.txt |
| SentenceBreakTest.txt | https://www.unicode.org/Public/18.0.0/ucd/auxiliary/SentenceBreakTest.txt |
| LineBreakTest.txt | https://www.unicode.org/Public/18.0.0/ucd/auxiliary/LineBreakTest.txt |

## Property data (input to scripts/generate-tables.swift)

| File | Source |
|------|--------|
| data/GraphemeBreakProperty.txt | https://www.unicode.org/Public/18.0.0/ucd/GraphemeBreakProperty.txt |
| data/WordBreakProperty.txt | https://www.unicode.org/Public/18.0.0/ucd/WordBreakProperty.txt |
| data/SentenceBreakProperty.txt | https://www.unicode.org/Public/18.0.0/ucd/SentenceBreakProperty.txt |
| data/LineBreak.txt | https://www.unicode.org/Public/18.0.0/ucd/LineBreak.txt |
| data/EastAsianWidth.txt | https://www.unicode.org/Public/18.0.0/ucd/EastAsianWidth.txt |
| data/emoji-data.txt | https://www.unicode.org/Public/18.0.0/ucd/emoji-data.txt |
| data/DerivedCoreProperties.txt | https://www.unicode.org/Public/18.0.0/ucd/DerivedCoreProperties.txt |
| data/UnicodeData.txt | https://www.unicode.org/Public/18.0.0/ucd/UnicodeData.txt |

The generated tables in Sources/TextSegmentation/Generated/ are committed;
CI regenerates them and fails if the output differs.

## Usage

The Unicode data files are used under the Unicode Terms of Use
(https://www.unicode.org/terms_of_use.html). No attribution is required
beyond this file.
