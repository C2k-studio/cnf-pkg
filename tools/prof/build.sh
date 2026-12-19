#!/bin/sh
# builds prof into _out/prof (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" prof.jex -o _out/prof
echo "built _out/prof"
