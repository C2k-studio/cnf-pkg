#!/bin/sh
# release.sh [JCMP]: test, build dist/jvp4 and write SHA256SUMS. Then: gh release create jvp4-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/jvp4_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/jvp4_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/jvp4 dist/jvp4
cp _out/jvp4-audio dist/jvp4-audio
tar cf dist/jvp4-files.tar -C dist jvp4-audio             # the helper goes into the folder of the tool (cnf unpacks NAME-files.tar there)
rm dist/jvp4-audio
( cd dist && sha256sum jvp4 jvp4-files.tar > SHA256SUMS && ls -l )
