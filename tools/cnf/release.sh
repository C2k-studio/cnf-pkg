#!/bin/sh
# release.sh [JCMP]: test, build dist/cnf and write SHA256SUMS. Then: gh release create cnf-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/jc_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/jc_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/cnf dist/cnf
( cd dist && sha256sum cnf > SHA256SUMS && ls -l )
# the old name: the same program under the name ex (gh release create ex-vX.Y.Z dist-ex/*), kept for three releases
rm -rf dist-ex; mkdir dist-ex
cp _out/cnf dist-ex/ex
( cd dist-ex && sha256sum ex > SHA256SUMS )
