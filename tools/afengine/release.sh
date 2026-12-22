#!/bin/sh
# release.sh [JCMP]: test, build dist/afengine and write SHA256SUMS. Then: gh release create afengine-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/afengine_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/afengine_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/afengine dist/afengine
cp _out/afengine-audio dist/afengine-audio
tar cf dist/afengine-files.tar -C dist afengine-audio             # the helper goes into the folder of the tool (cnf unpacks NAME-files.tar there)
rm dist/afengine-audio
( cd dist && sha256sum afengine afengine-files.tar > SHA256SUMS && ls -l )
