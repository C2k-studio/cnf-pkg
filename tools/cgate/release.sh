#!/data/data/com.termux/files/usr/bin/bash
# release.sh [JCMP] -- build dist/cgate with the compiler, test it, write SHA256SUMS. Then:  gh release create NAME-vX.Y.Z dist/* (the tag is cgate-vX.Y.Z) --title ... --notes ...
set -eu
export J2K_PATH="${J2K_PATH:-$HOME/Jcmp-libs/libs}"        # libcgate (#import <cgate>) comes from the libraries repository: jex lib install cgate
cd "$(dirname "$0")"
JCMP=${1:-jexcmp}
V=$(cat VERSION)
./test.sh "$JCMP" > ${TMPDIR:-/tmp}/cgate_test.txt 2>&1 || { tail -5 ${TMPDIR:-/tmp}/cgate_test.txt; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
"$JCMP" cgate.jex -o dist/cgate; chmod 755 dist/cgate
[ "$(dist/cgate --version)" = "cgate $V" ] || { echo "release: dist/cgate says $(dist/cgate --version), VERSION says $V"; exit 1; }
( cd dist && sha256sum cgate > SHA256SUMS && ls -l )
# the old name: the same program released as jurl (gh release create jurl-vX.Y.Z dist-jurl/*), kept for three releases
rm -rf dist-jurl; mkdir dist-jurl
cp dist/cgate dist-jurl/jurl
( cd dist-jurl && sha256sum jurl > SHA256SUMS )
