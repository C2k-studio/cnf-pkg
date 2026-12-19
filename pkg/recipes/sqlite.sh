# sqlite: the command line of SQLite (the amalgamation of the authors, public domain), built here with the library inside (no other package needed)
# needs: clang python
# test: sqlite3 --version
# upstream: sqlite-download https://www.sqlite.org/download.html
NAME=sqlite; VER=3.55.0; CODE=3550000
. "$(dirname "$0")/lib.sh"
: > "$DIST/$NAME.source"
cd "$W"; fetch "https://www.sqlite.org/2026/sqlite-autoconf-$CODE.tar.gz" src.tgz; tar xzf src.tgz; cd sqlite-autoconf-$CODE
mkdir -p "$W/tree/usr/bin" "$W/tree/usr/share/doc/sqlite"
cc -O2 -DSQLITE_ENABLE_FTS5 -DSQLITE_ENABLE_RTREE -DSQLITE_ENABLE_COLUMN_METADATA -DSQLITE_ENABLE_MATH_FUNCTIONS -DSQLITE_ENABLE_DBSTAT_VTAB -DHAVE_USLEEP=1 shell.c sqlite3.c -o "$W/tree/usr/bin/sqlite3" -lm -ldl
printf 'SQLite is in the public domain (https://www.sqlite.org/copyright.html). Built from the amalgamation %s of https://www.sqlite.org by C2k-studio.\n' "$VER" > "$W/tree/usr/share/doc/sqlite/copyright"
python3 -I "$HERE/../repack_tree.py" "$NAME" "$VER" "$DIST" pkg-"$NAME" - "$W/tree"
rm -rf "$W"
