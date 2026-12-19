#!/bin/sh
# release.sh [JCMP]: test, build dist/prof and write SHA256SUMS. Then: gh release create prof-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/prof_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/prof_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/prof dist/prof
( cd dist && sha256sum prof > SHA256SUMS && ls -l )
