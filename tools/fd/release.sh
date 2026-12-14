#!/bin/sh
# release.sh [JCMP]: test, build dist/fd and write SHA256SUMS. Then: gh release create fd-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/fd_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/fd_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/fd dist/fd
( cd dist && sha256sum fd > SHA256SUMS && ls -l )
