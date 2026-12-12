#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
C="$PWD/_out/column"
[ "$("$C" --version)" = "column $(cat VERSION)" ] || { echo "column test: --version differs from VERSION"; exit 1; }
got=$(printf 'name age city\nAnna 31 Bangkok\nBob 4 Chiang\n' | "$C" -t)
want='name  age  city
Anna  31   Bangkok
Bob   4    Chiang'
[ "$got" = "$want" ] || { echo "column test: -t: $got"; exit 1; }
got=$(printf 'a,b,c\n1,22,333\n' | "$C" -t -s , -o ' | ')
[ "$got" = "a | b  | c
1 | 22 | 333" ] || { echo "column test: -s -o: $got"; exit 1; }
[ "$(seq 1 4 | "$C")" = "1  2  3  4" ] || { echo "column test: list"; exit 1; }
[ -z "$(printf '' | "$C" -t)" ] || { echo "column test: empty"; exit 1; }
rc=0; "$C" -q >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "column test: unknown option is 2"; exit 1; }
echo "column test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
