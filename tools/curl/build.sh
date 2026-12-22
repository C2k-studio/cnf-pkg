#!/bin/sh
# builds curl into _out/curl (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" curl.jex -o _out/curl
echo "built _out/curl"
