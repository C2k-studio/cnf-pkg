#!/bin/sh
# release.sh [JCMP]: test, build dist/qrcode and write SHA256SUMS. Then: gh release create qrcode-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/qrcode_test.txt" 2>&1 < /dev/null || { tail -5 "${TMPDIR:-/tmp}/qrcode_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/qrcode dist/qrcode
( cd dist && sha256sum qrcode > SHA256SUMS && ls -l )
