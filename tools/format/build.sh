#!/bin/sh
# builds format into _out/format (needs jexcmp; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" format.jex -o _out/format
echo "built _out/format"
