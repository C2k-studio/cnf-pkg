#!/bin/sh
# pkg/glibc/make.sh: makes the package glibc-VERSION-linux-arm64.cpk (the minimal GNU C library runtime that lets a program built for glibc Linux run on Android:
# the loader and the libraries it asks for first). The files are taken from the glibc runtime of Termux (the package `glibc` of https://packages.termux.dev/apt/termux-glibc/ ,
# installed here with `pkg install glibc-repo glibc-runner`); they are the files of the glibc of their authors (LGPL-2.1-or-later), not changed.
# Run it on a phone that has that runtime. Usage: sh pkg/glibc/make.sh [OUTDIR]   (CNF=path of the cnf program, GLIBC=the folder of the runtime)
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
GLIBC=${GLIBC:-/data/data/com.termux/files/usr/glibc}
CNF=${CNF:-$ROOT/tools/cnf/_out/cnf}
OUT=${1:-$ROOT/_out/glibc}
VER=$("$GLIBC/lib/ld-linux-aarch64.so.1" --version | sed -n 1p | sed 's/.*release version \([0-9.]*\).*/\1/')
[ -n "$VER" ] || { echo "glibc make: cannot read the version of the loader"; exit 1; }
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
S="$W/glibc-runtime"; mkdir -p "$S/lib" "$S/doc"
for f in ld-linux-aarch64.so.1 libc.so.6 libm.so.6 libdl.so.2 libpthread.so.0 librt.so.1 libresolv.so.2 libgcc_s.so.1; do
  [ -f "$GLIBC/lib/$f" ] || { echo "glibc make: $GLIBC/lib/$f is missing"; exit 1; }
  cp -L "$GLIBC/lib/$f" "$S/lib/$f"
done
cp "$GLIBC/share/doc/glibc/copyright" "$S/doc/copyright"
[ -f "$GLIBC/share/doc/glibc/copyright.1" ] && cp "$GLIBC/share/doc/glibc/copyright.1" "$S/doc/copyright.1"
printf 'glibc %s, the files of the glibc runtime of Termux (https://packages.termux.dev/apt/termux-glibc/), not changed.\nThe GNU C library is free software under the GNU Lesser General Public License, version 2.1 or later;\nthe source is at https://ftp.gnu.org/gnu/glibc/ and the license texts are in copyright and copyright.1 here.\n' "$VER" > "$S/doc/README"
mkdir -p "$OUT"
( cd "$W" && tar --sort=name --mtime='1970-01-01' --owner=0 --group=0 -czf "$OUT/glibc-runtime-$VER.tar.gz" glibc-runtime )
SUM=$(sha256sum "$OUT/glibc-runtime-$VER.tar.gz" | cut -d' ' -f1)
R="$OUT/glibc.recipe"
{
  echo "name: glibc"
  echo "version: $VER"
  echo "summary: the GNU C library runtime (the loader and the libraries) so that a program built for glibc Linux runs on Android through cmsh or glibc-run"
  echo "license: LGPL-2.1-or-later"
  echo "home: https://www.gnu.org/software/libc/"
  echo "platforms: linux-arm64"
  echo "source: file://$OUT/glibc-runtime-$VER.tar.gz sha256=$SUM"
  echo "build: chmod 755 glibc-runtime/lib/ld-linux-aarch64.so.1"
  for f in ld-linux-aarch64.so.1 libc.so.6 libm.so.6 libdl.so.2 libpthread.so.0 librt.so.1 libresolv.so.2 libgcc_s.so.1; do echo "install: glibc-runtime/lib/$f -> glibc/lib/$f"; done
  echo "install: glibc-runtime/doc/copyright -> glibc/share/doc/glibc/copyright"
  echo "install: glibc-runtime/doc/README -> glibc/share/doc/glibc/README"
  [ -f "$S/doc/copyright.1" ] && echo "install: glibc-runtime/doc/copyright.1 -> glibc/share/doc/glibc/copyright.1"
  echo "test: stage/glibc/lib/ld-linux-aarch64.so.1 --version"
} > "$R"
"$CNF" build --recipe "$R" --out "$OUT"
ls -l "$OUT"/glibc-*.cpk
