#!/bin/sh
# release.sh [JCMP]: test, build dist/config and write SHA256SUMS. Then: gh release create config-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/config_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/config_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/config dist/config
( cd dist && sha256sum config > SHA256SUMS && ls -l )
