#!/bin/sh
# mailcli test: the standard words, then test_mailcli.py (gmailcli is the outside check: the same program, the same input, the same output and exit code)
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
A="$PWD/_out/mailcli"
[ "$("$A" --version)" = "mailcli $(cat VERSION)" ] || { echo "mailcli test: --version"; exit 1; }
"$A" --help >/dev/null || { echo "mailcli test: --help"; exit 1; }
[ "$("$A" --help | awk 'length > 38' | wc -l | tr -d ' ')" = 0 ] || { echo "mailcli test: a help line is longer than 38 columns"; exit 1; }
"$A" --words | head -1 | grep -q "^# mailcli $(cat VERSION)$" || { echo "mailcli test: --words: the first line"; exit 1; }
PY=$(command -v python3)
"$PY" test_mailcli.py "$A"
"$PY" test_e2e.py
