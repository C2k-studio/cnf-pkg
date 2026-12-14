#!/usr/bin/env python3
"""repack.py NAME VERSION DIST_DIR RELEASE_TAG DEPENDS FILE...
Repacks files of the Termux install (paths relative to its prefix, e.g. bin/sed share/doc/sed/copyright) as one package archive
DIST_DIR/NAME-VERSION-aarch64.tar.gz (the folder usr/ inside) and writes DIST_DIR/index-NAME.json: the line for index.json.
DEPENDS is a comma list (or - for none). Run with python3 -I. The licence file must be among the FILEs."""
import hashlib, json, os, sys, tarfile
name, ver, dist, tag, deps = sys.argv[1:6]
files = sys.argv[6:]
prefix = os.environ.get("PREFIX", "/data/data/com.termux/files/usr")
os.makedirs(dist, exist_ok=True)
out = os.path.join(dist, "%s-%s-aarch64.tar.gz" % (name, ver))
unpacked = 0
def clean(ti):
    ti.uid = ti.gid = 0; ti.uname = ti.gname = ""; ti.mtime = 0
    return ti
with tarfile.open(out, "w:gz") as tf:
    for f in files:
        src = os.path.join(prefix, f)
        unpacked += os.path.getsize(src)
        tf.add(src, arcname="usr/" + f, filter=clean)
h = hashlib.sha256(open(out, "rb").read()).hexdigest()
bins = [f for f in files if f.startswith("bin/")]
entry = {"name": name, "version": ver, "arch": "aarch64",
         "url": "https://github.com/C2k-studio/cnf-pkg/releases/download/%s/%s" % (tag, os.path.basename(out)),
         "sha256": h, "size": os.path.getsize(out), "unpacked": unpacked,
         "depends": [] if deps == "-" else deps.split(","), "bin": bins}
open(os.path.join(dist, "index-%s.json" % name), "w").write(json.dumps(entry) + "\n")
print(json.dumps(entry))
