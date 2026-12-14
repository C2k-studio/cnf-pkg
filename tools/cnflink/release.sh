#!/bin/sh
# release.sh [JCMP]: test, build dist/cnflink and write SHA256SUMS. Then: gh release create cnflink-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/cnflink_test.txt" 2>&1 < /dev/null || { tail -5 "${TMPDIR:-/tmp}/cnflink_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/cnflink dist/cnflink
( cd dist && sha256sum cnflink > SHA256SUMS && ls -l )
