# lua: the Lua language of its authors (MIT), built here from the source (the interpreter lua and the compiler luac, no readline)
# needs: clang make python
# test: lua -v
# upstream: html-link https://www.lua.org/ftp/ lua-([0-9.]+)\.tar\.gz
NAME=lua; VER=5.5.1
. "$(dirname "$0")/lib.sh"
: > "$DIST/$NAME.source"
cd "$W"; fetch "https://www.lua.org/ftp/lua-$VER.tar.gz" src.tgz; untgz src.tgz; cd lua-$VER
make -j$JOBS generic CC="$W/bin/clang" MYCFLAGS="-O2 -DLUA_USE_POSIX -DLUA_USE_DLOPEN" MYLIBS="-ldl -lm" >"$W/make.log" 2>&1 || { tail -12 "$W/make.log"; exit 1; }
mkdir -p "$W/tree/usr/bin" "$W/tree/usr/share/doc/lua"
cp src/lua src/luac "$W/tree/usr/bin/"
cp doc/readme.html "$W/tree/usr/share/doc/lua/" 2>/dev/null || true
printf 'Lua %s: Copyright (C) 1994-2024 Lua.org, PUC-Rio. MIT license: https://www.lua.org/license.html\n' "$VER" > "$W/tree/usr/share/doc/lua/copyright"
python3 -I "$HERE/../repack_tree.py" "$NAME" "$VER" "$DIST" pkg-"$NAME" - "$W/tree"
rm -rf "$W"
