#!/bin/sh
# builds cnf into _out/cnf (needs jexcmp 1.1.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" cnf.jex -o _out/cnf
echo "built _out/cnf"
