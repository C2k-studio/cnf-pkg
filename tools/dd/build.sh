#!/bin/sh
# builds dd into _out/dd (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" dd.jex -o _out/dd
echo "built _out/dd"
