#!/bin/sh
# builds cnflink into _out/cnflink (JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" cnflink.jex -o _out/cnflink
echo "built _out/cnflink"
