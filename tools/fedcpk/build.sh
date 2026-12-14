#!/bin/sh
# builds fedcpk into _out/fedcpk (JCMP=path chooses the compiler; it uses the library cgate: J2K_PATH=~/Jcmp-libs/libs, or jex lib install cgate)
set -eu
export J2K_PATH="${J2K_PATH:-$HOME/Jcmp-libs/libs}"
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" fedcpk.jex -o _out/fedcpk
echo "built _out/fedcpk"
