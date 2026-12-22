#!/bin/sh
# release.sh [JCMP]: test, build dist/ar and write SHA256SUMS. Then: gh release create ar-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/ar_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/ar_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/ar dist/ar
( cd dist && sha256sum ar > SHA256SUMS && ls -l )
