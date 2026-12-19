#!/bin/sh
# builds configj into _out/configj (needs jexcmp; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" configj.jex -o _out/configj
echo "built _out/configj"
