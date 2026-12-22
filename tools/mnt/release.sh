#!/bin/sh
# release.sh [JCMP]: test, build dist/mnt and write SHA256SUMS. Then: gh release create mnt-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/mnt_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/mnt_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/mnt dist/mnt
( cd dist && sha256sum mnt > SHA256SUMS && ls -l )
