#!/bin/sh
# builds install into _out/install (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" install.jex -o _out/install
echo "built _out/install"
