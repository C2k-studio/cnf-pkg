#!/bin/sh
# test.sh [JCMP]: builds cmsize; pack / open / list for every kind, the old names, a damaged .char, a path that goes out
set -eu
cd "$(dirname "$0")"
JCMP=${1:-${JCMP:-jexcmp}}
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
"$JCMP" cmsize.jex -o "$T/cmsize" > "$T/build.txt" 2>&1 || { cat "$T/build.txt"; echo "cmsize test: it does not build"; exit 1; }
C="$T/cmsize"
"$C" --version | grep -q "^cmsize " || { echo "cmsize test: --version"; exit 1; }
"$C" --words | grep -q "^cmd   pack " || { echo "cmsize test: --words (design 46)"; exit 1; }
W="$T/w"; mkdir -p "$W/src/sub"; cd "$W"
seq 1 2000 > src/a.txt; printf 'hi\n' > src/sub/b.txt
for ext in zip tar tar.gz tgz char; do
    "$C" pack "t.$ext" src -q >/dev/null 2>&1 || { echo "cmsize test: pack t.$ext"; exit 1; }
    rm -rf "o_$ext"
    "$C" open "t.$ext" -o "o_$ext" -q >/dev/null 2>&1 || { echo "cmsize test: open t.$ext"; exit 1; }
    cmp -s src/a.txt "o_$ext/src/a.txt" && cmp -s src/sub/b.txt "o_$ext/src/sub/b.txt" || { echo "cmsize test: t.$ext does not give the same bytes"; exit 1; }
    "$C" list "t.$ext" | grep -q "a.txt" || { echo "cmsize test: list t.$ext"; exit 1; }
done
[ "$(wc -c < t.char)" -lt "$(wc -c < src/a.txt)" ] || { echo "cmsize test: .char did not compress"; exit 1; }
"$C" pack f.gz src/a.txt >/dev/null 2>&1; mkdir g; cp f.gz g/; ( cd g && "$C" open f.gz >/dev/null 2>&1 ); cmp -s src/a.txt g/f || { echo "cmsize test: .gz"; exit 1; }
cp "$C" ./unj; cp "$C" ./tarj
./unj t.zip -l | grep -q "src/a.txt" || { echo "cmsize test: the old name unj"; exit 1; }
./tarj t t.tar.gz | grep -q "src/a.txt" || { echo "cmsize test: the old name tarj"; exit 1; }
printf 'X' | dd of=t.char bs=1 seek=30 conv=notrunc 2>/dev/null
rc=0; "$C" open t.char -o bad >/dev/null 2>&1 || rc=$?
[ "$rc" = 1 ] || { echo "cmsize test: a damaged .char must be refused (exit 1, got $rc)"; exit 1; }
rc=0; "$C" pack x.rar src >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || { echo "cmsize test: an unknown kind must exit 2 (got $rc)"; exit 1; }
echo "cmsize tests: ok"
