#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
X="$PWD/_out/xxd"
[ "$("$X" --version)" = "xxd $(cat VERSION)" ] || { echo "xxd test: --version differs from VERSION"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
printf 'Hello, xxd!\n\001\002\377' > "$T/x.bin"
got=$("$X" "$T/x.bin"); want='00000000: 4865 6c6c 6f2c 2078 7864 210a 0102 ff    Hello, xxd!....'
[ "$got" = "$want" ] || { echo "xxd test: the dump: $got"; exit 1; }
[ "$("$X" -p "$T/x.bin")" = "48656c6c6f2c20787864210a0102ff" ] || { echo "xxd test: plain"; exit 1; }
"$X" "$T/x.bin" | "$X" -r | cmp -s - "$T/x.bin" || { echo "xxd test: dump and back"; exit 1; }
"$X" -p "$T/x.bin" | "$X" -r | cmp -s - "$T/x.bin" || { echo "xxd test: plain and back"; exit 1; }
[ "$("$X" -l 5 -s 7 -c 4 "$T/x.bin" | head -n 1)" = "00000007: 7878 6421  xxd!" ] || { echo "xxd test: -l -s -c"; exit 1; }
[ "$("$X" -u -l 3 "$T/x.bin")" = "00000000: 4865 6C                                  Hel" ] || { echo "xxd test: -u"; exit 1; }
printf '' | "$X" | cmp -s - /dev/null || { echo "xxd test: empty input"; exit 1; }
if [ -n "$(command -v xxd)" ] && [ "$(command -v xxd)" != "$X" ]; then
  head -c 1000 "$X" > "$T/big"; "$X" "$T/big" > "$T/a"; xxd "$T/big" > "$T/b"; cmp -s "$T/a" "$T/b" || { echo "xxd test: differs from the real xxd"; exit 1; }
fi
rc=0; "$X" -q >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "xxd test: unknown option is 2"; exit 1; }
echo "xxd test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
