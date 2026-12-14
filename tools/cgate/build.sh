#!/bin/sh
# builds cgate into _out/cgate (needs jexcmp 1.2.0.0 or newer; the library deflate: J2K_PATH=folder, or jex lib install deflate)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
J2K_PATH="${J2K_PATH:-$HOME/Jcmp/build/libs}" "${JCMP:-jexcmp}" cgate.jex -o _out/cgate
echo "built _out/cgate"
