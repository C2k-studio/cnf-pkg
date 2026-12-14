#!/bin/sh
# release.sh [COMPILER]: test, build dist/cmsh and write SHA256SUMS. Then: gh release create cmsh-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh
rm -rf dist; mkdir dist
cp _out/cmsh dist/cmsh
( cd dist && sha256sum cmsh > SHA256SUMS && ls -l )
