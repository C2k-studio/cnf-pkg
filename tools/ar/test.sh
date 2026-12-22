#!/bin/sh
# ar test: the standard words, then test_ar.py (GNU ar as the oracle)
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
A="$PWD/_out/ar"
[ "$("$A" --version)" = "ar $(cat VERSION)" ] || { echo "ar test: --version"; exit 1; }
"$A" --help >/dev/null || { echo "ar test: --help"; exit 1; }
[ "$("$A" --help | awk 'length > 38' | wc -l | tr -d ' ')" = 0 ] || { echo "ar test: a help line is longer than 38 columns"; exit 1; }
"$A" --words | head -1 | grep -q "^# ar $(cat VERSION)$" || { echo "ar test: --words: the first line"; exit 1; }
PY=$(command -v python3)
"$PY" test_ar.py "$A"
