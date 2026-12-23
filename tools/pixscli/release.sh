#!/bin/sh
# release.sh [JCMP]: test, build dist/pixscli and write SHA256SUMS. Then: gh release create pixscli-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/pixscli_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/pixscli_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/pixscli dist/pixscli
( cd dist && sha256sum pixscli > SHA256SUMS && ls -l )
