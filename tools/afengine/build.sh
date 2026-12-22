#!/bin/sh
# builds afengine (static: no <native>) and its helper afengine-audio (dynamic: AAudio) into _out/  (needs jexcmp; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" afengine.jex -o _out/afengine
"${JCMP:-jexcmp}" audio.jex -o _out/afengine-audio
echo "built _out/afengine and _out/afengine-audio"
