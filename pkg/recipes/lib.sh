# lib.sh: what the recipes share (a recipe is  . lib.sh  then its own steps). A package is built here from the source of its authors, by the
# compiler of this machine, then packed with ../repack_tree.py. Usage of a recipe:  sh NAME.sh DIST_DIR
# The sha256 of the source that was built is written in DIST_DIR/NAME.source (what was fetched, so a later build can be compared with it).
set -eu
DIST=${1:?usage: sh NAME.sh DIST_DIR}
mkdir -p "$DIST"; DIST=$(cd "$DIST" && pwd)
HERE=$(cd "$(dirname "$0")" && pwd)
W=$(mktemp -d)
# clang of Termux needs its library folder in LD_LIBRARY_PATH; a small wrapper gives it to every program that starts clang (configure, make)
REALCLANG=$(command -v clang); mkdir -p "$W/bin"
for t in clang clang++; do printf '#!/bin/sh\nLD_LIBRARY_PATH="${LD_LIBRARY_PATH_CLANG:-/data/data/com.termux/files/usr/lib}" exec %s "$@"\n' "$(command -v $t)" > "$W/bin/$t"; chmod +x "$W/bin/$t"; done
PATH="$W/bin:$PATH"; export PATH
cc() { "$W/bin/clang" "$@"; }
cxx() { "$W/bin/clang++" "$@"; }
# fetch URL FILE : the source (https only)
fetch() { { command -v curl >/dev/null 2>&1 && curl -fsSL "$1" -o "$2"; } || python3 -I -c "import urllib.request,sys; open(sys.argv[2],'wb').write(urllib.request.urlopen(sys.argv[1], timeout=120).read())" "$1" "$2" || { echo "recipe: cannot fetch $1"; exit 1; }; echo "$(sha256sum "$2" | cut -d' ' -f1)  $(basename "$1")" >> "$DIST/$NAME.source"; }
# untgz FILE : unpack here (python's tarfile copies a hard link where the system does not allow one)
untgz() { python3 -I -c "import tarfile,sys; tarfile.open(sys.argv[1]).extractall('.')" "$1"; }
