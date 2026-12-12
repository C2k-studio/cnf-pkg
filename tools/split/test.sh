#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
S="$PWD/_out/split"
[ "$("$S" --version)" = "split $(cat VERSION)" ] || { echo "split test: --version differs from VERSION"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"
seq 1 10 > n.txt
"$S" -l 4 n.txt p_
[ "$(cat p_aa | tr '\n' ' ')" = "1 2 3 4 " ] && [ "$(cat p_ac | tr '\n' ' ')" = "9 10 " ] && [ ! -e p_ad ] || { echo "split test: -l"; exit 1; }
"$S" -b 7 n.txt
cat xaa xab xac | cmp -s - n.txt && [ ! -e xad ] || { echo "split test: -b"; exit 1; }
seq 1 5 | "$S" -l 2 - q_
[ "$(cat q_ac | tr '\n' ' ')" = "5 " ] || { echo "split test: stdin"; exit 1; }
rc=0; "$S" -q >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "split test: unknown option is 2"; exit 1; }
echo "split test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
