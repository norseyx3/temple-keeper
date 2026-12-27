"""Writes the line in README.md that names every champion, from scripts/heroes.gd."""
import re
s = open("scripts/heroes.gd", encoding="utf8").read()
order = re.findall(r'"(\w+)"', s[s.index("const ORDER := ["):s.index("]", s.index("const ORDER := ["))])
who = {h: re.search(r'^\t"%s": \{\s*\n\t\t"name": "([^"]+)".*?"role": "(\w+)"' % h, s, re.M).groups() for h in order}
parts = []
for role, many in [("Tank", "tanks"), ("Fighter", "fighters"), ("Ranged", "ranged"), ("Support", "support")]:
    l = [n for n, r in who.values() if r == role]; parts.append(", ".join(l[:-1]) + " and " + l[-1] + " (%s)" % many)
t = open("README.md", encoding="utf8").read()
open("README.md", "w", encoding="utf8").write(re.sub(r"\*\*Champions, \d+ of them:\*\*.*", lambda m: "**Champions, %d of them:** %s." % (len(order), ", ".join(parts)), t))
print(len(order), "champions")
