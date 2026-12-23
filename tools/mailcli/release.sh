#!/bin/sh
# release.sh [JCMP]: test, build dist/mailcli and write SHA256SUMS. Then: gh release create mailcli-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/mailcli_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/mailcli_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/mailcli dist/mailcli
( cd dist && sha256sum mailcli > SHA256SUMS && ls -l )
