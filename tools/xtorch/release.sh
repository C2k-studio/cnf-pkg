#!/bin/sh
# release.sh [JCMP]: test, build dist/xtorch and write SHA256SUMS. Then: gh release create xtorch-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/xtorch_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/xtorch_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/xtorch dist/xtorch
# the same program under the names xr and xaiorin (the assistant): they come with the files of the tool
mkdir -p _work; cp _out/xtorch _work/xr; cp _out/xtorch _work/xaiorin; chmod 755 _work/xr _work/xaiorin
tar cf dist/xtorch-files.tar -C _work xr xaiorin; rm -rf _work
( cd dist && sha256sum xtorch xtorch-files.tar > SHA256SUMS && ls -l )
