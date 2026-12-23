#!/bin/sh
# builds glibc-run into _out/glibc-run (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" glibc-run.jex -o _out/glibc-run
echo "built _out/glibc-run"
