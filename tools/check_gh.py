#!/usr/bin/env python3
"""check_gh.py [TOOL...]: how far each tool of ours follows the gh standard (docs/CLI-STANDARD.md, in the repo Jcmp).
Runs the built program (tools/NAME/dist/NAME, else _out/NAME): --version says "NAME VERSION"; --help exits 0; the top page has USAGE;
--words lists cmd / arg / flag lines; a wrong command exits 2 and names the word (only for a tool that has commands)."""
import os, subprocess, sys, re
root = os.path.join(os.path.dirname(os.path.abspath(__file__)))
names = sys.argv[1:] or sorted(d for d in os.listdir(root) if os.path.isdir(os.path.join(root, d)) and not d.startswith("_"))
def run(p, args):
    try:
        r = subprocess.run([p] + args, capture_output=True, text=True, timeout=10, stdin=subprocess.DEVNULL)
        return r.returncode, r.stdout + r.stderr
    except Exception as e:
        return -1, str(e)
rows = []; full = 0
for n in names:
    p = None
    for c in sorted((f"{root}/{n}/dist/{n}", f"{root}/{n}/_out/{n}"), key=lambda q: -(os.path.getmtime(q) if os.path.exists(q) else 0)):
        if os.path.isfile(c) and os.access(c, os.X_OK): p = c; break
    if not p: continue
    rc, o = run(p, ["--version"]); v = o.split("\n")[0].startswith(n + " ")
    rc, o = run(p, ["--help"]); h = rc == 0
    u = bool(re.search(r"^USAGE", o, re.M))
    rc, o = run(p, ["--words"]); w = bool(re.search(r"^(cmd|arg|flag) ", o, re.M))
    has_cmds = bool(re.search(r"^cmd ", o, re.M))
    if has_cmds or not w:
        rc, o2 = run(p, ["zzbadcommandzz"]); x = rc == 2 and "zzbadcommandzz" in o2
    else: x = True                                   # a tool with one job has no commands: nothing to get wrong
    ok = [v, h, u, w, x]; full += all(ok)
    rows.append((n, ok))
print("tool         version help  usage words wrong")
for n, ok in rows: print(f"{n:12} " + " ".join(("ok   " if k else "NO   ") for k in ok))
print(f"--- {len(rows)} tools checked, fully on the standard: {full}")
