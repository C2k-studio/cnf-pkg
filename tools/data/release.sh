#!/bin/sh
# release.sh [JCMP]: test, build dist/data and write SHA256SUMS. Then: gh release create data-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/data_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/data_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/data dist/data
( cd dist && sha256sum data > SHA256SUMS && ls -l )
