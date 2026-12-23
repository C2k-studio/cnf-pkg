#!/bin/sh
# awk test: the standard words, then test_awk.py (gawk is the outside check: the same program, the same input, the same output and exit code)
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
A="$PWD/_out/awk"
[ "$("$A" --version)" = "awk $(cat VERSION)" ] || { echo "awk test: --version"; exit 1; }
"$A" --help >/dev/null || { echo "awk test: --help"; exit 1; }
[ "$("$A" --help | awk 'length > 38' | wc -l | tr -d ' ')" = 0 ] || { echo "awk test: a help line is longer than 38 columns"; exit 1; }
"$A" --words | head -1 | grep -q "^# awk $(cat VERSION)$" || { echo "awk test: --words: the first line"; exit 1; }
rc=0; "$A" --nope >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "awk test: a wrong option must exit 2, got $rc"; exit 1; }
PY=$(command -v python3)
"$PY" test_awk.py "$A"
