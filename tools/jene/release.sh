#!/bin/sh
# release.sh [JCMP]: test, build dist/jene and write SHA256SUMS. Then: gh release create jene-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/jene_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/jene_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/jene dist/jene
( cd dist && sha256sum jene > SHA256SUMS && ls -l )
