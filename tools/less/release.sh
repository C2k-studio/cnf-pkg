#!/bin/sh
# release.sh [JCMP]: test, build dist/less and write SHA256SUMS. Then: gh release create less-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/less_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/less_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/less dist/less
( cd dist && sha256sum less > SHA256SUMS && ls -l )
