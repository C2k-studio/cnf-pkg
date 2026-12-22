#!/bin/sh
# dd test: the standard words, then test_dd.py (GNU dd as the oracle)
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
A="$PWD/_out/dd"
[ "$("$A" --version)" = "dd $(cat VERSION)" ] || { echo "dd test: --version"; exit 1; }
"$A" --help >/dev/null || { echo "dd test: --help"; exit 1; }
[ "$("$A" --help | awk 'length > 38' | wc -l | tr -d ' ')" = 0 ] || { echo "dd test: a help line is longer than 38 columns"; exit 1; }
"$A" --words | head -1 | grep -q "^# dd $(cat VERSION)$" || { echo "dd test: --words: the first line"; exit 1; }
PY=$(command -v python3)
"$PY" test_dd.py "$A"
