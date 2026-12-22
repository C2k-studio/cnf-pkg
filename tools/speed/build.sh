#!/bin/sh
# builds speed into _out/speed (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" speed.jex -o _out/speed
echo "built _out/speed"
