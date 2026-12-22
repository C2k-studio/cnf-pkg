#!/bin/sh
# release.sh [JCMP]: test, build dist/traceroute and write SHA256SUMS. Then: gh release create traceroute-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/traceroute_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/traceroute_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/traceroute dist/traceroute
( cd dist && sha256sum traceroute > SHA256SUMS && ls -l )
