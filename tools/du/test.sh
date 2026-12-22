#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
B="$PWD/_out/du"
[ "$("$B" --version)" = "du $(cat VERSION)" ] || { echo "du test: --version differs from VERSION"; exit 1; }
python3 test_du.py "$B" || exit 1
[ "$("$B" --help | awk 'length > 38' | wc -l | tr -d ' ')" = 0 ] || { echo "du test: a help line is longer than 38 columns"; exit 1; }
echo "du test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
