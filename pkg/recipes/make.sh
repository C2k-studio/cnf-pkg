# make: GNU make of its authors (GPL-3.0-or-later), built here
# upstream: html-link https://ftp.gnu.org/gnu/make/ make-([0-9.]+)\.tar\.gz
NAME=make; VER=4.4.1
. "$(dirname "$0")/lib.sh"
: > "$DIST/$NAME.source"
cd "$W"; fetch "https://ftp.gnu.org/gnu/make/make-$VER.tar.gz" src.tgz; tar xzf src.tgz; cd make-$VER
./configure --prefix=/usr --disable-nls --without-guile CC="$W/bin/clang" CFLAGS="-O2" >"$W/configure.log" 2>&1 || { tail -5 "$W/configure.log"; exit 1; }
make -j$JOBS >"$W/make.log" 2>&1 || { tail -5 "$W/make.log"; exit 1; }
mkdir -p "$W/tree/usr/bin" "$W/tree/usr/share/doc/make"
cp make "$W/tree/usr/bin/make"
cp COPYING "$W/tree/usr/share/doc/make/copyright"
python3 -I "$HERE/../repack_tree.py" "$NAME" "$VER" "$DIST" pkg-"$NAME" - "$W/tree"
rm -rf "$W"
