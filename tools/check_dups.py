#!/usr/bin/env python3
"""check_dups.py: one home for every piece of code (owner, 2026-12-20: "no duplicates, check").
  1. a library name must not be in both Jcmp/std and Jcmp-libs/libs (when the two repositories are next to this one)
  2. a .j file with the same name must not be copied into several tools (it is a library of Jcmp-libs), except the three files
     of the package layer (core.j, pkg.j, manage.j): they are copies that diverged; the number of different functions is a BASELINE that may only go down
Prints what is wrong; exit 1 when something is. Run from the repository root: python3 tools/check_dups.py"""
import glob, os, re, sys
bad = 0
home = os.path.expanduser("~")
std = os.path.join(home, "Jcmp", "std"); libs = os.path.join(home, "Jcmp-libs", "libs")
if os.path.isdir(std) and os.path.isdir(libs):
    a = {f for f in os.listdir(std) if f.endswith(".j")}; b = {f for f in os.listdir(libs) if f.endswith(".j")}
    for f in sorted(a & b):
        print("dups: %s is in std/ AND in Jcmp-libs/libs" % f); bad = 1
else:
    print("dups: (std/ and libs/ not found next to this repository: part 1 skipped)")
FINE = {"core.j", "pkg.j", "manage.j"}
byname = {}
for p in glob.glob("tools/*/*.j"):
    byname.setdefault(os.path.basename(p), []).append(p)
for n, ps in sorted(byname.items()):
    if len(ps) > 1 and n not in FINE:
        print("dups: %s is copied into %d tools: %s (make it a library of Jcmp-libs)" % (n, len(ps), ", ".join(ps))); bad = 1
def funcs(path):
    s = open(path).read(); out = {}
    for m in re.finditer(r'^(?:[A-Za-z0-9_<>\[\]]+ )+([A-Za-z_0-9]+)\(([^)]*)\) \{\n', s, re.M):
        i = m.end(); d = 1; j = i
        while d > 0 and j < len(s):
            c = s[j]; d += (c == '{') - (c == '}'); j += 1
        out[m.group(1)] = s[m.start():j]
    return out
BASE = {("jex", "core.j"): 8, ("jex", "pkg.j"): 8, ("jex", "manage.j"): 10}       # functions that differ from the copy of cnf (2026-12-20)
for (t, f), allowed in BASE.items():
    J = funcs("tools/%s/%s" % (t, f)); C = funcs("tools/cnf/%s" % f)
    diff = sum(1 for n in J if n in C and J[n] != C[n])
    if diff > allowed:
        print("dups: tools/%s/%s differs from tools/cnf/%s in %d functions (the baseline is %d: it may only go down)" % (t, f, f, diff, allowed)); bad = 1
    elif diff < allowed:
        print("dups: good news: tools/%s/%s differs in %d functions, the baseline says %d: lower BASE in tools/check_dups.py" % (t, f, diff, allowed))
print("dups: ok" if not bad else "dups: FAIL")
sys.exit(bad)
