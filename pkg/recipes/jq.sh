# jq: the JSON command line tool of its authors (MIT), built here from the release tarball (it carries the oniguruma library of its authors)
# upstream: github-release jqlang/jq jq-
NAME=jq; VER=1.8.2
. "$(dirname "$0")/lib.sh"
: > "$DIST/$NAME.source"
cd "$W"; fetch "https://github.com/jqlang/jq/releases/download/jq-$VER/jq-$VER.tar.gz" src.tgz; untgz src.tgz; cd jq-$VER
./configure --prefix=/usr --disable-docs --disable-maintainer-mode --with-oniguruma=builtin --enable-static --disable-shared CC="$W/bin/clang" >"$W/configure.log" 2>&1 || { tail -8 "$W/configure.log"; exit 1; }
make -j$JOBS >"$W/make.log" 2>&1 || { tail -8 "$W/make.log"; exit 1; }
mkdir -p "$W/tree/usr/bin" "$W/tree/usr/share/doc/jq"
cp jq "$W/tree/usr/bin/jq"
cp COPYING "$W/tree/usr/share/doc/jq/copyright"
python3 -I "$HERE/../repack_tree.py" "$NAME" "$VER" "$DIST" pkg-"$NAME" - "$W/tree"
rm -rf "$W"
