#!/bin/sh
# builds whois into _out/whois (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" whois.jex -o _out/whois
echo "built _out/whois"
