#!/bin/sh
# builds traceroute into _out/traceroute (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" traceroute.jex -o _out/traceroute
echo "built _out/traceroute"
