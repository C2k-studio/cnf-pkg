#!/bin/sh
# builds fmtj into _out/fmtj (needs jexcmp; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" fmtj.jex -o _out/fmtj
echo "built _out/fmtj"
