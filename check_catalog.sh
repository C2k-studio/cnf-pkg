#!/bin/sh
# check_catalog.sh -- is the catalog true? For every tool of tools.txt: a row in README.md, tools/NAME/README.md, a line in versions.txt,
# versions.txt = tools/NAME/VERSION = the first numbered "## " heading of tools/NAME/CHANGELOG.md (a "## Unreleased" above it is skipped) (when the source is here), install-NAME.sh;
# tools.txt and the table of README.md in a-z order; no line with two spaces or a missing "|".
# A missing install-NAME.sh is only a NOTE (install.sh NAME installs any tool that has a release: CN-2b). Prints one line "PROBLEM name: what" for each problem, "NOTE name: what" for each note, and
# "catalog: N tools, M problems, K notes"; exit 1 when M > 0 (notes never make it 1).  Run: sh check_catalog.sh  (from anywhere)
cd "$(dirname "$0")" || exit 1
exec python3 -I - <<'PY'
import os, re, sys
probs = []
notes = []
def bad(name, what): probs.append("PROBLEM %s: %s" % (name, what))
def note(name, what): notes.append("NOTE %s: %s" % (name, what))
def lines(p):
    try: return open(p, encoding="utf-8").read().split("\n")
    except OSError: bad("-", "cannot read " + p); return []
tools = []                                   # tools.txt: NAME|what|group
for i, l in enumerate(lines("tools.txt"), 1):
    if not l.strip() or l.startswith("#"): continue
    if l.count("|") < 2: bad(l.split("|")[0], "tools.txt line %d: a missing '|' (need NAME|what|group)" % i)
    if "  " in l: bad(l.split("|")[0], "tools.txt line %d: two spaces" % i)
    tools.append(l.split("|")[0])
vers = {}
for i, l in enumerate(lines("versions.txt"), 1):
    if not l.strip() or l.startswith("#"): continue
    if "  " in l: bad(l.split(" ")[0], "versions.txt line %d: two spaces" % i)
    w = l.split()
    if len(w) != 2: bad(w[0] if w else "-", "versions.txt line %d: not 'NAME VERSION'" % i); continue
    if w[0] in vers: bad(w[0], "versions.txt: the name is twice")
    vers[w[0]] = w[1]
rows = []                                    # the table of README.md: | [NAME](tools/NAME/README.md) | text |
TABLE = "docs/use/tools.md" if os.path.isfile("docs/use/tools.md") else "README.md"       # the cover is short (README-STANDARD): the table of tools lives in docs/use/tools.md
for i, l in enumerate([x.replace("](../../tools/", "](tools/") for x in lines(TABLE)], 1):
    m = re.match(r"\| \[([^\]]+)\]\(tools/([^/)]+)/README\.md\) \|", l)
    if l.startswith("| [") and not m: bad("-", "README.md line %d: a table row that is not '| [NAME](tools/NAME/README.md) | ...'" % i)
    if m:
        rows.append(m.group(1))
        if m.group(1) != m.group(2): bad(m.group(1), "README.md line %d: the link goes to tools/%s" % (i, m.group(2)))
        if "  " in l: bad(m.group(1), "README.md line %d: two spaces" % i)
        if l.count("|") < 3 or not l.rstrip().endswith("|"): bad(m.group(1), "README.md line %d: a missing '|'" % i)
for t, what in ((tools, "tools.txt"), (rows, "the table of README.md")):
    for a, b in zip(t, t[1:]):
        if a > b: bad(b, "%s is not in a-z order: '%s' comes after '%s'" % (what, b, a))
    for n in {x for x in t if t.count(x) > 1}: bad(n, what + ": the name is twice")
for n in tools:
    if n not in rows: bad(n, "no row in the table of README.md")
    if not os.path.isfile("tools/%s/README.md" % n): bad(n, "tools/%s/README.md does not exist" % n)
    if n not in vers: bad(n, "no line in versions.txt")
    if not os.path.isfile("install-%s.sh" % n): note(n, "install-%s.sh does not exist (install.sh %s works without it)" % (n, n))
    vf = "tools/%s/VERSION" % n
    if os.path.isfile(vf):
        v = open(vf).read().strip()
        if n in vers and vers[n] != v: bad(n, "versions.txt says %s, tools/%s/VERSION says %s" % (vers[n], n, v))
        cl = "tools/%s/CHANGELOG.md" % n
        if not os.path.isfile(cl): bad(n, cl + " does not exist")
        else:
            h = [l for l in open(cl, encoding="utf-8").read().split("\n") if l.startswith("## ") and l[3:].strip().lower() != "unreleased"]   # the Unreleased section is kept current on top: the first numbered heading counts
            first = h[0][3:].split()[0].lstrip("v") if h and h[0][3:].split() else ""
            if not h: bad(n, cl + " has no '## ' heading")
            elif first != v: bad(n, "the first heading of %s is '%s', VERSION is %s" % (cl, h[0], v))
for n in rows:
    if n not in tools: bad(n, "a row in README.md but not in tools.txt")
for n in vers:
    if n not in tools: bad(n, "a line in versions.txt but not in tools.txt")
print("\n".join(probs + notes))
print("catalog: %d tools, %d problems, %d notes" % (len(tools), len(probs), len(notes)))
sys.exit(1 if probs else 0)
PY
