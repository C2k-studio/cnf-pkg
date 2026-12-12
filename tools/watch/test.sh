#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
P="$PWD/_out/watch"
[ "$("$P" --version)" = "watch $(cat VERSION)" ] || { echo "watch test: --version differs from VERSION"; exit 1; }
"$P" --help >/dev/null || { echo "watch test: --help"; exit 1; }
want() { [ "$2" = "$3" ] || { echo "watch test: $1"; echo "--- wanted"; echo "$2"; echo "--- got"; echo "$3"; exit 1; }; }
want "a command run three times (no terminal)" "hi
hi
hi" "$("$P" -c 3 -n 0.1 echo hi)"
want "a pipe in one word goes through jsh" "b
b" "$("$P" -c 2 -n 0.1 'echo a | tr a b')"
want "-e stops when the answer is the same twice" "same
same" "$("$P" -e -c 9 -n 0.1 echo same)"
want "without a terminal and without a count: once" "once" "$("$P" echo once)"
"$P" -n 0.01 echo x >/dev/null 2>&1 && { echo "watch test: -n 0.01 must be refused"; exit 1; }
[ $? -eq 0 ] || true
"$P" >/dev/null 2>&1 && { echo "watch test: no command must fail"; exit 1; }
"$P" -z echo >/dev/null 2>&1 && { echo "watch test: an unknown option must fail"; exit 1; }
python3 screen_test.py "$P" >/dev/null || { echo "watch test: the screen (screen_test.py)"; exit 1; }
echo "watch test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
