#!/bin/sh
# release.sh [JCMP]: test, build dist/compass and write SHA256SUMS. Then: gh release create compass-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/compass_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/compass_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/compass dist/compass
( cd dist && sha256sum compass > SHA256SUMS && ls -l )
