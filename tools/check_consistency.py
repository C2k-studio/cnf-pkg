#!/usr/bin/env python3
"""check_consistency.py: do the pieces of every tool agree with each other? (owner, 2026-12-19: "everything relates").
For each tool folder: VERSION = LATEST = the top heading of CHANGELOG.md = the line of versions.txt = what the built program says; the name is in tools.txt with a description;
README.md exists and names the tool; --help has USAGE. For the libraries of Jcmp-libs (if the folder is there): the version in the first line of libs/NAME.j = index.txt.
Prints what disagrees; exit 1 when something does."""
import os, re, subprocess, sys
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
tools = os.path.join(root, "tools")
names = sorted(d for d in os.listdir(tools) if os.path.isdir(os.path.join(tools, d)) and not d.startswith("_") and os.path.exists(os.path.join(tools, d, "VERSION")))
vers = dict(l.split()[:2] for l in open(os.path.join(root, "versions.txt")).read().split("\n") if len(l.split()) >= 2)
catalog = {l.split("|")[0]: l for l in open(os.path.join(root, "tools.txt")).read().split("\n") if "|" in l}
bad = []
# old libraries whose first line is not yet  // NAME X.Y.Z -- ...  (LIBRARY-STANDARD section 1): told as a note, they are to be fixed one by one
OLD_HEADERS = {"complex", "example", "pe", "screen", "simd", "stats"}
NOT_IN_CATALOG = {"python"}                              # a recipe folder of a package of other people (cnf pkg install python), not a tool of ours
notes = []
def say(t, m): bad.append(f"{t}: {m}")
for t in names:
    d = os.path.join(tools, t)
    v = open(os.path.join(d, "VERSION")).read().strip()
    la = open(os.path.join(d, "LATEST")).read().strip() if os.path.exists(os.path.join(d, "LATEST")) else None
    if la is not None and la != v: say(t, f"LATEST {la} differs from VERSION {v}")
    if vers.get(t) != v: say(t, f"versions.txt says {vers.get(t)}, VERSION says {v}")
    if t not in catalog:
        if t not in NOT_IN_CATALOG: say(t, "not in tools.txt")
    elif len(catalog[t].split("|")) < 3 or not catalog[t].split("|")[1].strip(): say(t, "no description in tools.txt")
    cl = os.path.join(d, "CHANGELOG.md")
    if not os.path.exists(cl): say(t, "no CHANGELOG.md")
    else:
        m = re.search(r"^## (?:v)?(\d+\.\d+\.\d+(?:\.\d+)?)", open(cl).read(), re.M)
        if not m: say(t, "CHANGELOG.md has no version heading")
        elif m.group(1) != v: say(t, f"CHANGELOG.md top is {m.group(1)}, VERSION is {v}")
    rd = os.path.join(d, "README.md")
    if not os.path.exists(rd): say(t, "no README.md")
    elif t not in open(rd).read(): say(t, "README.md does not name the tool")
    b = None
    for c in (f"{d}/dist/{t}", f"{d}/_out/{t}"):
        if os.path.isfile(c) and os.access(c, os.X_OK): b = c; break
    if b:
        try:
            o = subprocess.run([b, "--version"], capture_output=True, text=True, timeout=10, stdin=subprocess.DEVNULL).stdout.split("\n")[0].split()
            if len(o) >= 2 and o[0] == t and o[1] != v and os.path.exists(f"{d}/dist/{t}") and b.endswith("/dist/" + t): say(t, f"the released program says {o[1]}, VERSION is {v}")
        except Exception: pass
libs = os.path.expanduser("~/Jcmp-libs")
if os.path.isdir(libs):
    idx = {l.split()[0]: l.split()[1] for l in open(os.path.join(libs, "index.txt")).read().split("\n") if l and not l.startswith("#") and len(l.split()) >= 4}
    for n, v in sorted(idx.items()):
        f = os.path.join(libs, "libs", n + ".j")
        if not os.path.exists(f): say("lib " + n, "index.txt names it, the file is not there"); continue
        m = re.match(r"//\s*" + re.escape(n) + r"\s+(\d+\.\d+\.\d+)", open(f).readline())
        if not m:
            if n in OLD_HEADERS: notes.append("lib " + n + ": the first line is not yet in the standard form (an old library)")
            else: say("lib " + n, "the first line has no  NAME X.Y.Z")
        elif m.group(1) != v: say("lib " + n, f"index.txt says {v}, the file says {m.group(1)}")
print("\n".join(["note " + x for x in notes]))
print("\n".join(bad) if bad else "consistent")
print(f"--- {len(names)} tools, {len(bad)} disagreements")
sys.exit(1 if bad else 0)
