#!/bin/sh
# builds mnt into _out/mnt (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" mnt.jex -o _out/mnt
echo "built _out/mnt"
