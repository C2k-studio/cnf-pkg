#!/bin/sh
# release.sh [JCMP]: test, build dist/fedcpk and write SHA256SUMS. Then: gh release create fedcpk-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/fc_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/fc_test.txt"; echo "release: the tests fail"; exit 1; }
sh ./build.sh > /dev/null
rm -rf dist; mkdir dist
cp _out/fedcpk dist/fedcpk
( cd dist && sha256sum fedcpk > SHA256SUMS && ls -l )
