#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
B="$PWD/_out/du"
[ "$("$B" --version)" = "du $(cat VERSION)" ] || { echo "du test: --version differs from VERSION"; exit 1; }
D=$(mktemp -d); mkdir -p "$D/a/b" "$D/c"
head -c 3000 /dev/zero > "$D/a/f1"; head -c 5000 /dev/zero > "$D/a/b/f2"; head -c 1048576 /dev/zero > "$D/c/big"
[ "$("$B" -s -b "$D")" = "1056576	$D" ] || { echo "du test: total"; exit 1; }
[ "$("$B" -b "$D/a/b")" = "5000	$D/a/b" ] || { echo "du test: one folder"; exit 1; }
[ "$("$B" -s -h "$D/c")" = "1.0M	$D/c" ] || { echo "du test: human size"; exit 1; }
[ "$("$B" -d 0 -b "$D")" = "1056576	$D" ] || { echo "du test: -d 0"; exit 1; }
[ "$("$B" -t -b "$D" | sed -n 2p)" = "1048576	$D/c" ] || { echo "du test: -t order"; exit 1; }
[ "$("$B" -a -d 1 -b "$D/a" | wc -l | tr -d ' ')" = 3 ] || { echo "du test: -a lists files"; exit 1; }
"$B" /no/such/folder 2>/dev/null && { echo "du test: missing folder is an error"; exit 1; }
rm -rf "$D"
echo "du test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
