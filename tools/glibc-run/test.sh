#!/bin/sh
# glibc-run test: the standard words, then test_glibc_run.py (a fake loader, a shell script, stands for the glibc loader)
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
A="$PWD/_out/glibc-run"
[ "$("$A" --version)" = "glibc-run $(cat VERSION)" ] || { echo "glibc-run test: --version"; exit 1; }
"$A" --help >/dev/null || { echo "glibc-run test: --help"; exit 1; }
[ "$("$A" --help | awk 'length > 38' | wc -l | tr -d ' ')" = 0 ] || { echo "glibc-run test: a help line is longer than 38 columns"; exit 1; }
"$A" --words | head -1 | grep -q "^# glibc-run $(cat VERSION)$" || { echo "glibc-run test: --words: the first line"; exit 1; }
PY=$(command -v python3)
"$PY" test_glibc_run.py "$A"
