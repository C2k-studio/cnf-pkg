#!/bin/sh
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
CLI_DIR="$PWD"
V="$PWD/_out/files"
fail() { echo "files test: $1"; exit 1; }

[ "$("$V" --version)" = "files $(cat VERSION)" ] || fail "--version differs from VERSION"
"$V" --help | grep -q "files trash" || fail "--help has no trash"

T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"
mkdir -p "$T/d/sub"
printf 'hello world\n' > "$T/d/a.txt"
printf 'hello world\n' > "$T/d/b.txt"
printf 'something else\n' > "$T/d/c.txt"
printf 'xx' > "$T/d/sub/s.txt"

out=$("$V" ls "$T/d") || fail "ls rc: $out"
echo "$out" | grep -q "a.txt" || fail "ls must list a.txt: $out"
echo "$out" | grep -q "^dir " || fail "ls must mark sub as a dir: $out"

out=$("$V" du "$T/d") || fail "du rc: $out"
echo "$out" | grep -q "total" || fail "du must print a total: $out"
echo "$out" | grep -q "sub/" || fail "du must show sub as a folder: $out"

out=$("$V" dup "$T/d") || fail "dup rc: $out"
echo "$out" | grep -q "a.txt  =  b.txt" || fail "dup must find a.txt and b.txt equal: $out"
echo "$out" | grep -q "c.txt" && fail "dup must not mention c.txt (it differs): $out"

out=$("$V" trash "$T/d/c.txt") || fail "trash rc: $out"
[ ! -e "$T/d/c.txt" ] || fail "trash must remove the file from its place"
[ -e "$HOME/.trash/c.txt" ] || fail "trash must move it into ~/.trash"
out=$("$V" trash -list) || fail "trash -list rc: $out"
echo "$out" | grep -q "c.txt" || fail "trash -list must show c.txt: $out"

( cd "$T/d" && "$V" restore c.txt ) >/dev/null || fail "restore rc"
[ -e "$T/d/c.txt" ] || fail "restore must bring the file back"
[ ! -e "$HOME/.trash/c.txt" ] || fail "restore must remove it from the trash can"

"$V" trash "$T/d/c.txt" >/dev/null
"$V" trash "$T/no-such-file" 2>&1 | grep -q "there is no" || fail "trash on a missing file must say so"
out=$("$V" empty-trash) || fail "empty-trash rc: $out"
[ ! -e "$HOME/.trash/c.txt" ] || fail "empty-trash must remove the file for good"
out2=$("$V" trash -list)
echo "$out2" | grep -q "empty" || fail "the trash can must be empty now: $out2"

"$V" ls "$T/no-such-dir" 2>&1 | grep -q "is not a folder" || fail "ls on a missing folder must say so"

echo "files tests passed"
sh "$CLI_DIR/test_cli.sh" || exit 1
