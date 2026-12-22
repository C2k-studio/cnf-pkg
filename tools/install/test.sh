#!/bin/sh
# install test: the standard words, then test_install.py (GNU install as the oracle)
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
A="$PWD/_out/install"
[ "$("$A" --version)" = "install $(cat VERSION)" ] || { echo "install test: --version"; exit 1; }
"$A" --help >/dev/null || { echo "install test: --help"; exit 1; }
[ "$("$A" --help | awk 'length > 38' | wc -l | tr -d ' ')" = 0 ] || { echo "install test: a help line is longer than 38 columns"; exit 1; }
"$A" --words | head -1 | grep -q "^# install $(cat VERSION)$" || { echo "install test: --words: the first line"; exit 1; }
PY=$(command -v python3)
"$PY" test_install.py "$A"
