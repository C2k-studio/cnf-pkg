#!/bin/sh
# release.sh [JCMP]: test, build dist/vaken and write SHA256SUMS. Then: gh release create vaken-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/vaken_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/vaken_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/vaken dist/vaken
( cd dist && sha256sum vaken > SHA256SUMS && ls -l )
