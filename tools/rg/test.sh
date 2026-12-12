#!/bin/sh
# builds rg and checks it on a small tree
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
G="$PWD/_out/rg"
[ "$("$G" --version)" = "rg $(cat VERSION)" ] || { echo "rg test: --version differs from VERSION"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"
mkdir -p src/deep .git .hide
printf 'int main() {\n    int total = 0;\n    total += add(total, 2);\n    return Total;\n}\n' > src/main.jex
printf 'add(a, b) {\r\n  return a + b;\r\n}\r\n' > src/deep/add.js
printf 'subtotal here\nสวัสดี total ครับ\nlast total' > notes.txt
printf 'total\000total\n' > data.bin
echo total > .git/config; echo total > .hide/x
printf 'x\033[31mtotal\007\n' > esc.log
ln -s .. src/up
check() {                                   # check name want args...
    want=$2; name=$1; shift 2
    got=$("$G" "$@" 2>&1) || { echo "rg test: $name: exit $?: $got"; exit 1; }
    [ "$got" = "$want" ] || { echo "rg test: $name: rg $*"; echo "--- got"; echo "$got"; echo "--- want"; echo "$want"; exit 1; }
}
check "all files, binary and hidden left out" "esc.log:1:x [31mtotal 
notes.txt:1:subtotal here
notes.txt:2:สวัสดี total ครับ
notes.txt:3:last total
src/main.jex:2:    int total = 0;
src/main.jex:3:    total += add(total, 2);
src/main.jex:4:    return Total;" total
check "a capital: exact" "src/main.jex:4:    return Total;" Total
check "capitals count with -s" "src/main.jex:2:    int total = 0;
src/main.jex:3:    total += add(total, 2);" -s total src
check "capitals do not with -i" "src/main.jex:2:    int total = 0;
src/main.jex:3:    total += add(total, 2);
src/main.jex:4:    return Total;" -i TOTAL src
check "whole words" "notes.txt:2:สวัสดี total ครับ
notes.txt:3:last total" -w total notes.txt
check "one ending" "src/deep/add.js:1:add(a, b) {
src/main.jex:3:    total += add(total, 2);" "add(" -e js -e jex
check "the names of the files" "notes.txt
src/main.jex" -l total notes.txt src
check "counts" "notes.txt:3
src/main.jex:3" -c total notes.txt src
check "a pattern" "src/deep/add.js:2:  return a + b;
src/main.jex:4:    return Total;" -E 'return [aT]' src
check "context" "src/main.jex-1-int main() {
src/main.jex:2:    int total = 0;
src/main.jex-3-    total += add(total, 2);" -C 1 "int total" src
check "Thai" "notes.txt:2:สวัสดี total ครับ" ครับ
check "hidden too" ".hide/x:1:total" -H total .hide
check "a dash first" "src/main.jex:3:    total += add(total, 2);" -- "+= add" src
rc=0; out=$("$G" zzzz 2>&1) || rc=$?; [ $rc -eq 1 ] && [ -z "$out" ] || { echo "rg test: nothing found must exit 1: $rc $out"; exit 1; }
for bad in "" "-e" "-C x word" "--wrong word" "word nofolder"; do
    rc=0; out=$("$G" $bad 2>&1) || rc=$?
    [ $rc -eq 2 ] || { echo "rg test: rg $bad must exit 2, got $rc: $out"; exit 1; }
    case "$out" in *panic*|*exception*) echo "rg test: $bad: $out"; exit 1 ;; esac
done
# a long line is shown around the word
python3 -c "open('long.min.js','w').write('a'*5000+'NEEDLE'+'b'*5000+'\n')"
n=$("$G" NEEDLE long.min.js | wc -c); [ "$n" -lt 400 ] || { echo "rg test: a long line is cut ($n bytes)"; exit 1; }
"$G" NEEDLE long.min.js | grep -q "NEEDLE" || { echo "rg test: the cut line keeps the word"; exit 1; }
# a large tree stays quick
python3 -c "
import os
os.makedirs('big')
for i in range(400):
    open('big/f%d.txt' % i, 'w').write(''.join('line %d of file %d with some words in it\n' % (k, i) for k in range(1000)))
open('big/f7.txt', 'a').write('the rare word xylophone\n')
"
start=$(date +%s); check "large" "big/f7.txt:1001:the rare word xylophone" xylophone big; [ $(($(date +%s) - start)) -le 5 ] || { echo "rg test: 16 MB must take at most 5 s"; exit 1; }
"$G" --help | grep -q "rg WORD" || { echo "rg test: help"; exit 1; }
if "$G" --help | awk 'length > 40 { bad = 1 } END { exit !bad }'; then echo "rg test: the help is wider than 40"; exit 1; fi
echo "rg test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
