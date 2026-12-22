#!/bin/sh
# release.sh [JCMP]: test, build dist/whois and write SHA256SUMS. Then: gh release create whois-vX.Y.Z dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/whois_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/whois_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/whois dist/whois
( cd dist && sha256sum whois > SHA256SUMS && ls -l )
