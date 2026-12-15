#!/bin/sh
# release.sh [JCMP]: test, build dist/cnf and write SHA256SUMS. Then: gh release create cnf-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh "$JCMP" > "${TMPDIR:-/tmp}/jc_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/jc_test.txt"; echo "release: the tests fail"; exit 1; }
JCMP="$JCMP" sh ./build.sh >/dev/null || { echo "release: the build fails"; exit 1; }
rm -rf dist; mkdir dist
cp _out/cnf dist/cnf
( cd dist && sha256sum cnf > SHA256SUMS && ls -l )
