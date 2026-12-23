#!/bin/sh
# builds awk into _out/awk (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" awk.jex -o _out/awk
echo "built _out/awk"
