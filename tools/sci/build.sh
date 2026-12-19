#!/bin/sh
# builds sci into _out/sci (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" sci.jex -o _out/sci
echo "built _out/sci"
