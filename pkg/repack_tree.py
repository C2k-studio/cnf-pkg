#!/usr/bin/env python3
"""repack_tree.py NAME VERSION DIST_DIR RELEASE_TAG DEPENDS TREE_DIR
Makes one package archive from a prepared folder TREE_DIR (it holds usr/...): DIST_DIR/NAME-VERSION-aarch64.tar.gz and the line of
DIST_DIR/index-NAME.json for index.json. DEPENDS is a comma list or -. bin = the files of usr/bin. Run with python3 -I."""
import hashlib, json, os, sys, tarfile
name, ver, dist, tag, deps, tree = sys.argv[1:7]
os.makedirs(dist, exist_ok=True)
out = os.path.join(dist, "%s-%s-aarch64.tar.gz" % (name, ver))
def clean(ti):
    ti.uid = ti.gid = 0; ti.uname = ti.gname = ""; ti.mtime = 0
    return ti
unpacked = 0
with tarfile.open(out, "w:gz") as tf:
    for root, dirs, files in os.walk(tree):
        dirs.sort()
        for f in sorted(files):
            p = os.path.join(root, f)
            if not os.path.islink(p): unpacked += os.path.getsize(p)
            tf.add(p, arcname=os.path.relpath(p, tree), filter=clean, recursive=False)
h = hashlib.sha256(open(out, "rb").read()).hexdigest()
bindir = os.path.join(tree, "usr", "bin")
bins = ["bin/" + f for f in sorted(os.listdir(bindir))] if os.path.isdir(bindir) else []
entry = {"name": name, "version": ver, "arch": "aarch64",
         "url": "https://github.com/C2k-studio/cnf-pkg/releases/download/%s/%s" % (tag, os.path.basename(out)),
         "sha256": h, "size": os.path.getsize(out), "unpacked": unpacked,
         "depends": [] if deps == "-" else deps.split(","), "bin": bins}
open(os.path.join(dist, "index-%s.json" % name), "w").write(json.dumps(entry) + "\n")
print(json.dumps(entry))
