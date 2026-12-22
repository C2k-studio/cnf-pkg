#!/bin/sh
# builds afsicli into _out/afsicli (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" afsicli.jex -o _out/afsicli
echo "built _out/afsicli"
