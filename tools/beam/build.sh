#!/bin/sh
# builds beam into _out/beam (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" beam.jex -o _out/beam
echo "built _out/beam"
