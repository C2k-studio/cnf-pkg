#!/bin/sh
# test.sh [JCMP]: builds ex and checks the help pages and the message of a wrong word (docs/CLI-STANDARD.md in the compiler repository)
set -eu
cd "$(dirname "$0")"
JCMP=${1:-jexcmp}
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
"$JCMP" ex.jex -o "$T/ex" > "$T/build.txt" 2>&1 || { cat "$T/build.txt"; echo "ex test: it does not build"; exit 1; }
E="$T/ex"
"$E" --version | grep -q "^ex " || { echo "ex test: --version"; exit 1; }
for c in install update unstall search list tools pack doctor setting theme font app restart run info perm; do
    "$E" help $c > "$T/h1.txt" 2>&1 || { echo "ex test: help $c does not exit 0"; exit 1; }
    "$E" $c --help > "$T/h2.txt" 2>&1 || { echo "ex test: $c --help does not exit 0"; exit 1; }
    cmp -s "$T/h1.txt" "$T/h2.txt" || { echo "ex test: help $c differs from $c --help"; exit 1; }
    grep -q "^USAGE" "$T/h1.txt" || { echo "ex test: the page of $c has no USAGE"; exit 1; }
done
rc=0; got=$("$E" instal 2>&1) || rc=$?
[ "$rc" = 2 ] || { echo "ex test: a wrong command must exit 2 (got $rc)"; exit 1; }
case "$got" in *'unknown command "instal"'*'^^^^^^'*'did you mean:  ex install'*'commands: '*) ;; *) echo "ex test: the message of a wrong command: $got"; exit 1 ;; esac
rc=0; "$E" help nosuch >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || { echo "ex test: help of a page that does not exist must exit 2"; exit 1; }
echo "ex tests: ok"
