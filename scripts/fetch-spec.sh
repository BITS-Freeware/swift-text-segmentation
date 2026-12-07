#!/bin/sh
# Downloads the UAX #14 revision this project follows (Unicode 18.0.0, revision 57) and saves a plain-text copy in
# .spec/tr14.txt for reading with grep and sed. The text is under the Unicode Terms of Use, which allow copies for
# personal or internal use but not public distribution, so .spec/ is git-ignored: never commit it or quote long
# passages of it into this repository. Usage: scripts/fetch-spec.sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p .spec
curl -fsSL https://www.unicode.org/reports/tr14/tr14-57.html -o .spec/tr14.html
python3 -I - .spec/tr14.html > .spec/tr14.txt <<'PY'
import html.parser, re, sys
class P(html.parser.HTMLParser):
    def __init__(self):
        super().__init__(); self.out = []; self.skip = 0
    def handle_starttag(self, tag, attrs):
        if tag in ("script", "style"): self.skip += 1
        if tag in ("p", "br", "tr", "h1", "h2", "h3", "h4", "li", "div", "table", "pre"): self.out.append("\n")
        if tag in ("td", "th"): self.out.append(" | ")
    def handle_endtag(self, tag):
        if tag in ("script", "style"): self.skip -= 1
        if tag in ("p", "h1", "h2", "h3", "h4", "li", "tr", "table"): self.out.append("\n")
    def handle_data(self, data):
        if not self.skip: self.out.append(data)
p = P(); p.feed(open(sys.argv[1], encoding="utf-8").read())
t = re.sub(r"[ \t]+", " ", "".join(p.out)); t = re.sub(r"\n\s*\n+", "\n\n", t)
print(t.strip())
PY
echo "saved .spec/tr14.txt ($(wc -l < .spec/tr14.txt) lines). Rules: grep -n '^LB[0-9]' .spec/tr14.txt"
