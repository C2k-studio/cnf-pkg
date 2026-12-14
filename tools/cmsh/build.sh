#!/bin/sh
# builds cmsh and its helper jbox into _out/ (JCMP=path chooses the compiler; needs jexcmp 1.2.49 or newer)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" cmsh.jex -o _out/cmsh
"${JCMP:-jexcmp}" ../jbox/jbox.jex -o _out/jbox
echo "built _out/cmsh and _out/jbox"
