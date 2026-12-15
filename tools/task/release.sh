#!/bin/sh
# release.sh [JCMP]: test, build dist/task and write SHA256SUMS. Then: gh release create task-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/cal_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/cal_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/task dist/task
( cd dist && sha256sum task > SHA256SUMS && ls -l )
# the old name: the same program released as top (gh release create top-vX.Y.Z dist-top/*), kept for three releases; started as `top` it says `top X.Y.Z` for --version
rm -rf dist-top; mkdir dist-top
cp _out/task dist-top/top
( cd dist-top && sha256sum top > SHA256SUMS )
