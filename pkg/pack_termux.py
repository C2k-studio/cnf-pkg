#!/usr/bin/env python3
"""pack_termux.py DIST_DIR TAG_PREFIX NAME...   (run with python3 -I, in Termux)
Packs Termux packages that are installed here (unchanged: the files that dpkg lists, without the manuals and the translations) into archives
DIST_DIR/NAME-VERSION-aarch64.tar.gz, with every package they depend on that is not in pkg/index.json yet (those are packed too), and writes
DIST_DIR/index-NAME.json for each. The release of a package is TAG_PREFIX-NAME (the tag is in the url). A file with an absolute shebang of Termux
is reported: such a script cannot run in the app until its first line is changed."""
import hashlib, json, os, re, subprocess, sys, tarfile
dist, tagp = sys.argv[1], sys.argv[2]
want = sys.argv[3:]
PREFIX = "/data/data/com.termux/files/"
index = json.load(open(os.path.expanduser("~/jget/pkg/index.json")))
have = {p["name"] for p in index}
SKIP_DEPS = {"termux-exec", "termux-tools", "dpkg", "apt", "bash", "coreutils", "busybox"}
SKIP_DIRS = ("usr/share/man/", "usr/share/info/", "usr/share/locale/", "usr/share/bash-completion/", "usr/share/zsh/")
def sh(*a):
    return subprocess.run(a, capture_output=True, text=True).stdout
def deps_of(name):
    out = []
    for part in sh("dpkg-query", "-W", "-f=${Depends}", name).split(","):
        n = re.split(r"[ |(]", part.strip())[0]
        if n and n not in SKIP_DEPS: out.append(n)
    return out
def installed(name): return subprocess.run(["dpkg", "-s", name], capture_output=True).returncode == 0
order, seen = [], set()
def visit(n):
    if n in seen or n in have: return
    seen.add(n)
    if not installed(n): print("  (not installed here, skipped: %s)" % n); return
    for d in deps_of(n): visit(d)
    order.append(n)
for n in want:
    if n in have: print("%s is in the index already" % n); continue
    visit(n)
os.makedirs(dist, exist_ok=True)
def clean(ti):
    ti.uid = ti.gid = 0; ti.uname = ti.gname = ""; ti.mtime = 0
    return ti
for n in order:
    ver = sh("dpkg-query", "-W", "-f=${Version}", n)
    files = [f for f in sh("dpkg", "-L", n).split("\n") if f.startswith(PREFIX)]
    out = os.path.join(dist, "%s-%s-aarch64.tar.gz" % (n, ver.replace(":", ".")))
    unpacked = 0; bins = []; warn = []
    with tarfile.open(out, "w:gz") as tf:
        for f in sorted(files):
            rel = "usr/" + f[len(PREFIX + "usr/"):] if f.startswith(PREFIX + "usr/") else None
            if rel is None or os.path.isdir(f) and not os.path.islink(f): continue
            if any(rel.startswith(s) for s in SKIP_DIRS): continue
            if not os.path.lexists(f): continue
            if not os.path.islink(f):
                unpacked += os.path.getsize(f)
                try:
                    head = open(f, "rb").read(64)
                    if head.startswith(b"#!") and b"com.termux" in head.split(b"\n")[0]: warn.append(rel)
                except Exception: pass
            if rel.startswith("usr/bin/") and rel.count("/") == 2: bins.append(rel[4:])
            tf.add(f, arcname=rel, filter=clean, recursive=False)
    h = hashlib.sha256(open(out, "rb").read()).hexdigest()
    deps = [d for d in deps_of(n) if d in have or d in order]
    entry = {"name": n, "version": ver, "arch": "aarch64", "url": "https://github.com/C2k-studio/cnf-pkg/releases/download/%s-%s/%s" % (tagp, n, os.path.basename(out)),
             "sha256": h, "size": os.path.getsize(out), "unpacked": unpacked, "depends": deps, "bin": sorted(bins)}
    open(os.path.join(dist, "index-%s.json" % n), "w").write(json.dumps(entry) + "\n")
    print("%s %s: %d files, %.1f MB packed, depends %s%s" % (n, ver, len(files), entry["size"] / 1e6, deps, ("  SHEBANG of Termux in: " + ", ".join(warn[:4])) if warn else ""))
