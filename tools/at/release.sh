#!/bin/sh
# release.sh [JCMP]: test, build dist/at and write SHA256SUMS. Then: gh release create at-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/at_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/at_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/at dist/at
( cd dist && sha256sum at > SHA256SUMS && ls -l )
