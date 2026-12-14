#!/bin/sh
# release.sh [JCMP]: test, build dist/exai and write SHA256SUMS. Then: gh release create exai-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/exai_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/exai_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/exai dist/exai
cp model/yunet.exm dist/yunet.exm
( cd dist && sha256sum exai yunet.exm > SHA256SUMS && ls -l )
