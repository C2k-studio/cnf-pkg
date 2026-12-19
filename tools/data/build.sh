#!/bin/sh
# builds data into _out/data (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" data.jex -o _out/data
echo "built _out/data"
