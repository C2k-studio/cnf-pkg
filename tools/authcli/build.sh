#!/bin/sh
# builds authcli into _out/authcli (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
# shared.local (NOT in git) holds the shared project:  url=...  and  key=...  (the public key): they are built into the program; without the file the program has no shared project
set -eu
cd "$(dirname "$0")"
mkdir -p _out
if [ -f shared.local ]; then
    u=$(sed -n 's/^url=//p' shared.local | head -1); k=$(sed -n 's/^key=//p' shared.local | head -1)
    sed -e "s|@SHARED_URL@|$u|" -e "s|@SHARED_KEY@|$k|" authcli.jex > _authcli_build.jex
    "${JCMP:-jexcmp}" _authcli_build.jex -o _out/authcli
    rm -f _authcli_build.jex
else
    "${JCMP:-jexcmp}" authcli.jex -o _out/authcli
fi
echo "built _out/authcli"
