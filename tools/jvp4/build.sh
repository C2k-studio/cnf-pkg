#!/bin/sh
# builds jvp4 (static: no <native>) and its helper jvp4-audio (dynamic: AAudio) into _out/  (needs jexcmp; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" jvp4.jex -o _out/jvp4
"${JCMP:-jexcmp}" audio.jex -o _out/jvp4-audio
echo "built _out/jvp4 and _out/jvp4-audio"
