#!/bin/sh
# release.sh [JCMP]: test, build dist/exlink and write SHA256SUMS. Then: gh release create exlink-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/exlink_test.txt" 2>&1 < /dev/null || { tail -5 "${TMPDIR:-/tmp}/exlink_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/exlink dist/exlink
( cd dist && sha256sum exlink > SHA256SUMS && ls -l )
