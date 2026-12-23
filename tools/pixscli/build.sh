#!/bin/sh
# builds pixscli into _out/pixscli (needs jexcmp 1.2.49 or newer; JCMP=path chooses the compiler). The engine pix2d is in lib/ (a copy of pix2d/src/pix2d.j);
# the library png (and deflate) is found through J2K_PATH (default $HOME/Jcmp-libs/libs).
set -eu
cd "$(dirname "$0")"
export J2K_PATH="$PWD/lib:${J2K_PATH:-$HOME/Jcmp-libs/libs}"
mkdir -p _out
"${JCMP:-jexcmp}" pixscli.jex -o _out/pixscli
echo "built _out/pixscli"
