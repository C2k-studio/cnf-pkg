# ninja: the build tool of its authors (Apache-2.0), built here with its own bootstrap script
# upstream: github-release ninja-build/ninja v
NAME=ninja; VER=1.13.2
. "$(dirname "$0")/lib.sh"
: > "$DIST/$NAME.source"
cd "$W"; fetch "https://github.com/ninja-build/ninja/archive/refs/tags/v$VER.tar.gz" src.tgz; tar xzf src.tgz; cd ninja-$VER
CXX="$W/bin/clang++" CC="$W/bin/clang" python3 configure.py --bootstrap >"$W/make.log" 2>&1 || { tail -8 "$W/make.log"; exit 1; }
mkdir -p "$W/tree/usr/bin" "$W/tree/usr/share/doc/ninja"
cp ninja "$W/tree/usr/bin/ninja"
cp COPYING "$W/tree/usr/share/doc/ninja/copyright"
python3 -I "$HERE/../repack_tree.py" "$NAME" "$VER" "$DIST" pkg-"$NAME" libc++ "$W/tree"
rm -rf "$W"
