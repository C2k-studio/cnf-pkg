#!/bin/sh
# builds config into _out/config (needs jexcmp; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" config.jex -o _out/config
echo "built _out/config"
