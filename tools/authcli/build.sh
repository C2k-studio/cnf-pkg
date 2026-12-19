#!/bin/sh
# builds authcli into _out/authcli (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" authcli.jex -o _out/authcli
echo "built _out/authcli"
