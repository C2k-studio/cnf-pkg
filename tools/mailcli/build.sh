#!/bin/sh
# builds mailcli into _out/mailcli (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
export J2K_PATH="${J2K_PATH:-$HOME/Jcmp-libs/libs}"        # the library mime (and later imap, smtp) is found there
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" mailcli.jex -o _out/mailcli
echo "built _out/mailcli"
