#!/bin/sh
# builds ar into _out/ar (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" ar.jex -o _out/ar
echo "built _out/ar"
