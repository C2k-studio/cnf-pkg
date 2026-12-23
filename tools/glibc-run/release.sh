#!/bin/sh
# release.sh [JCMP]: test, build dist/glibc-run and write SHA256SUMS. Then: gh release create glibc-run-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/glibc-run_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/glibc-run_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/glibc-run dist/glibc-run
( cd dist && sha256sum glibc-run > SHA256SUMS && ls -l )
