#!/bin/sh
# prof: the biggest function is found (a program of jexcmp with a label file; a program of the system with ELF symbols), the options, the exit code, the standard
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null 2>&1
P="$PWD/_out/prof"
W="${TMPDIR:-/tmp}/prof_test.$$"
mkdir -p "$W"; trap 'rm -rf "$W"' EXIT
fail() { echo "prof test: $1"; exit 1; }
[ "$("$P" --version)" = "prof $(cat VERSION)" ] || fail "--version differs from VERSION"
"$P" --help | grep -q "^USAGE" || fail "--help"
"$P" --words | grep -q "^flag  --every" || fail "--words"
rc=0; "$P" --nope true >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || fail "an unknown option must exit 2 (got $rc)"
rc=0; "$P" >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || fail "no program must exit 2 (got $rc)"
cat > "$W/busy.jex" <<'J'
#import <stdlib>
i64 hot(i64 n) { if n < 2 { return n; } return hot(n - 1) + hot(n - 2); }
i64 cold(i64 n) { if n < 2 { return n; } return cold(n - 1) + cold(n - 2); }
i64 main() { i64 t = hot(36); t += cold(27); jout << t << "\n"; return 7; }
J
"${JCMP:-jexcmp}" "$W/busy.jex" -o "$W/busy" -xmap "$W/busy.map" >/dev/null 2>&1 || fail "cannot build the test program"
rc=0; "$P" "$W/busy" >"$W/out" 2>"$W/err" || rc=$?
[ "$rc" = 7 ] || fail "prof exits with the code of the program (got $rc)"
[ "$(cat "$W/out")" = "$(( 14930352 + 196418 ))" ] || fail "the program's own output must pass through ($(cat "$W/out"))"
grep -q "^prof: [0-9]* samples" "$W/err" || fail "the header line"
sed -n '/function (module)/{n;p;}' "$W/err" | grep -q "hot (busy)" || fail "hot must be the biggest function"
"$P" --top 1 --every 2 "$W/busy" 2>&1 >/dev/null | grep -q "hot (busy)" || fail "--top and --every"
"$P" --json --top 2 "$W/busy" 2>/dev/null | python3 -I -c "import json,sys; d=json.loads(sys.stdin.readlines()[-1]); assert d['samples']>0 and d['functions'][0]['name']=='hot'" || fail "--json"
if "${JCMP:-jexcmp}" "$W/busy.jex" -o "$W/busyl" -xmap "$W/busyl.map" -xlines "$W/busyl.lines" >/dev/null 2>&1; then
    "$P" "$W/busyl" 2>&1 >/dev/null | grep -q "busy.jex:2 *hot" || fail "--lines: the rows must be source lines (busy.jex:2)"
fi
mv "$W/busy.map" "$W/other.map"
"$P" --map "$W/other.map" "$W/busy" 2>&1 >/dev/null | grep -q "hot (busy)" || fail "--map FILE"
"$P" "$W/busy" 2>&1 >/dev/null | grep -q "no symbols" || fail "a program without labels says [no symbols]"
"$P" cat /data/data/com.termux/files/usr/glibc/lib/libc.so.6 2>&1 >/dev/null | grep -q "(libc.so.6)" || [ ! -f /data/data/com.termux/files/usr/glibc/lib/libc.so.6 ] || fail "ELF symbols of a shared library"
rc=0; "$P" nosuchprogram_x >/dev/null 2>&1 || rc=$?; [ "$rc" = 127 ] || fail "a missing program exits 127 (got $rc)"
echo "prof test: ok"
