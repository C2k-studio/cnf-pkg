# lib.sh: what the recipes share (a recipe is  . lib.sh  then its own steps). A package is built here from the source of its authors, by the
# compiler of this machine, then packed with ../repack_tree.py. Usage of a recipe:  sh NAME.sh DIST_DIR
# The sha256 of the source that was built is written in DIST_DIR/NAME.source (what was fetched, so a later build can be compared with it).
set -eu
DIST=${1:?usage: sh NAME.sh DIST_DIR}
mkdir -p "$DIST"; DIST=$(cd "$DIST" && pwd)
HERE=$(cd "$(dirname "$0")" && pwd)
W=$(mktemp -d)
# AUTO: the number of jobs follows the cores of this machine (at most 8, at least 1): the recipes say  make -j$JOBS
JOBS=$( (nproc 2>/dev/null || getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2) | head -1 ); [ "$JOBS" -gt 8 ] 2>/dev/null && JOBS=8; [ "$JOBS" -ge 1 ] 2>/dev/null || JOBS=2; export JOBS
# AUTO: when a recipe stops (it said exit 1), its logs are kept in CNF_LOGDIR (cnf build tells where) and the work folder is removed: nothing is left behind
CNF_LOGDIR=${CNF_LOGDIR:-}
cleanup() { if [ -n "$CNF_LOGDIR" ] && [ -d "$W" ]; then mkdir -p "$CNF_LOGDIR" 2>/dev/null; cp "$W"/*.log "$CNF_LOGDIR"/ 2>/dev/null; fi; rm -rf "$W"; }
trap cleanup EXIT
# clang of Termux needs its library folder in LD_LIBRARY_PATH; a small wrapper gives it to every program that starts clang (configure, make)
REALCLANG=$(command -v clang); mkdir -p "$W/bin"
for t in clang clang++; do printf '#!/bin/sh\nLD_LIBRARY_PATH="${LD_LIBRARY_PATH_CLANG:-/data/data/com.termux/files/usr/lib}" exec %s "$@"\n' "$(command -v $t)" > "$W/bin/$t"; chmod +x "$W/bin/$t"; done
PATH="$W/bin:$PATH"; export PATH
cc() { "$W/bin/clang" "$@"; }
cxx() { "$W/bin/clang++" "$@"; }
# fetch URL FILE : the source (https only)
# AUTO: a source that was fetched before (the same address) is taken from the cache (CNF_SRC_CACHE, default ~/.cache/cnf-src): a second build does not download again
SRC_CACHE=${CNF_SRC_CACHE:-${HOME:-/tmp}/.cache/cnf-src}
fetch() { cached="$SRC_CACHE/$(printf '%s' "$1" | sha256sum | cut -d' ' -f1)"; if [ -s "$cached" ]; then cp "$cached" "$2"; echo "$(sha256sum "$2" | cut -d' ' -f1)  $(basename "$1")" >> "$DIST/$NAME.source"; return 0; fi; fetch_net "$1" "$2"; mkdir -p "$SRC_CACHE" 2>/dev/null && cp "$2" "$cached" 2>/dev/null || true; }
fetch_net() { { command -v curl >/dev/null 2>&1 && curl -fsSL "$1" -o "$2"; } || python3 -I -c "import urllib.request,sys; open(sys.argv[2],'wb').write(urllib.request.urlopen(sys.argv[1], timeout=120).read())" "$1" "$2" || { echo "recipe: cannot fetch $1"; exit 1; }; echo "$(sha256sum "$2" | cut -d' ' -f1)  $(basename "$1")" >> "$DIST/$NAME.source"; }
# untgz FILE : unpack here (python's tarfile copies a hard link where the system does not allow one)
untgz() { python3 -I -c "import tarfile,sys; tarfile.open(sys.argv[1]).extractall('.')" "$1"; }
