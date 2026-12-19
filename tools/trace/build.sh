#!/bin/sh
# builds trace into _out/trace (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" trace.jex -o _out/trace
echo "built _out/trace"
