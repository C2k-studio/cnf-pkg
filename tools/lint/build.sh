#!/bin/sh
# builds lint into _out/lint (needs jexcmp; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" lint.jex -o _out/lint
echo "built _out/lint"
