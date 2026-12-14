#!/bin/sh
# builds cmsize into _out/cmsize (JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" cmsize.jex -o _out/cmsize
echo "built _out/cmsize"
