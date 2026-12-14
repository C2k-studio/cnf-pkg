#!/bin/sh
# release.sh [JCMP]: test, build dist/cmsize and write SHA256SUMS. Then: gh release create cmsize-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/cm_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/cm_test.txt"; echo "release: the tests fail"; exit 1; }
sh ./build.sh > /dev/null
rm -rf dist; mkdir dist
cp _out/cmsize dist/cmsize
( cd dist && sha256sum cmsize > SHA256SUMS && ls -l )
