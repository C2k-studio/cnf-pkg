#!/bin/sh
# release.sh [JCMP]: test, build dist/fmtj and write SHA256SUMS. Then: gh release create fmtj-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/fmtj_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/fmtj_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/fmtj dist/fmtj
( cd dist && sha256sum fmtj > SHA256SUMS && ls -l )
