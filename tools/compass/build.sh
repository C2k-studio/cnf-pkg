#!/bin/sh
# builds compass into _out/compass (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" compass.jex -o _out/compass
echo "built _out/compass"
