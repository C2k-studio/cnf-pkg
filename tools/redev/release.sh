#!/bin/sh
# release.sh [JCMP]: test, build dist/redev and write SHA256SUMS. Then: gh release create redev-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/cal_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/cal_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/redev dist/redev
( cd dist && sha256sum redev > SHA256SUMS && ls -l )
