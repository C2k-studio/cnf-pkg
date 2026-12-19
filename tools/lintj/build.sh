#!/bin/sh
# builds lintj into _out/lintj (needs jexcmp; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" lintj.jex -o _out/lintj
echo "built _out/lintj"
