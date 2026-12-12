#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
P="$PWD/_out/less"
[ "$("$P" --version)" = "less $(cat VERSION)" ] || { echo "less test: --version differs from VERSION"; exit 1; }
"$P" --help >/dev/null || { echo "less test: --help"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
printf 'one\ntwo\nthree\n' > "$T/a.txt"
want() { [ "$2" = "$3" ] || { echo "less test: $1"; echo "--- wanted"; echo "$2"; echo "--- got"; echo "$3"; exit 1; }; }
want "no terminal: it copies the text" "one
two
three" "$("$P" "$T/a.txt")"
want "two files are copied one after the other" "one
two
three
one
two
three" "$("$P" "$T/a.txt" "$T/a.txt")"
want "a pipe is copied" "one
two
three" "$(cat "$T/a.txt" | "$P")"
printf 'a\0b\n' > "$T/bin"
"$P" "$T/bin" >/dev/null 2>&1 && { echo "less test: a binary file must be refused"; exit 1; }
"$P" "$T/none" >/dev/null 2>&1 && { echo "less test: a missing file must fail"; exit 1; }
"$P" -z "$T/a.txt" >/dev/null 2>&1 && { echo "less test: an unknown option must fail"; exit 1; }
TMPDIR="$T" python3 screen_test.py "$P" >/dev/null || { echo "less test: the screen (screen_test.py)"; exit 1; }
echo "less test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
