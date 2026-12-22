#!/bin/sh
# release.sh [JCMP]: test, build dist/curl and write SHA256SUMS. Then: gh release create curl-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/curl_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/curl_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/curl dist/curl
( cd dist && sha256sum curl > SHA256SUMS && ls -l )
