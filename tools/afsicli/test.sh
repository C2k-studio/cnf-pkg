#!/bin/sh
# afsicli test: the standard words, then test_scan.py (fixtures from the format specs, a pretend mujic)
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
A="$PWD/_out/afsicli"
[ "$("$A" --version)" = "afsicli $(cat VERSION)" ] || { echo "afsicli test: --version"; exit 1; }
"$A" --help >/dev/null || { echo "afsicli test: --help"; exit 1; }
[ "$("$A" --help | awk 'length > 38' | wc -l | tr -d ' ')" = 0 ] || { echo "afsicli test: a help line is longer than 38 columns"; exit 1; }
"$A" --words | head -1 | grep -q "^# afsicli $(cat VERSION)$" || { echo "afsicli test: --words: the first line"; exit 1; }
PY=$(command -v python3)
"$PY" test_scan.py "$A"
"$PY" test_inline.py "$A"
