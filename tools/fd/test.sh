#!/bin/sh
# builds fd and checks it on a small tree
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
F="$PWD/_out/fd"
[ "$("$F" --version)" = "fd $(cat VERSION)" ] || { echo "fd test: --version differs from VERSION"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"
mkdir -p src/deep/config docs .secret/inside .git/x "my folder"
touch report.pdf src/app.js src/Report2.txt src/deep/lib.js src/deep/config/config.json docs/annual-report.PDF docs/note.md .secret/report.key .git/x/report .hidden.js "my folder/a report.txt" config
ln -s .. docs/up; ln -s nowhere broken
check() {                                   # check "name" "expected lines" args...
    want=$2; name=$1; shift 2
    got=$("$F" "$@" 2>&1) || { echo "fd test: $name: exit $?: $got"; exit 1; }
    [ "$got" = "$want" ] || { echo "fd test: $name: fd $*"; echo "--- got"; echo "$got"; echo "--- want"; echo "$want"; exit 1; }
}
check "a part of the name, capitals alike" "docs/annual-report.PDF
my folder/a report.txt
report.pdf
src/Report2.txt" report
check "a capital in the word: exact" "src/Report2.txt" Report
check "one ending" "docs/annual-report.PDF
report.pdf" -e pdf
check "an ending in a folder" "src/app.js
src/deep/lib.js" -e js src
check "two endings" "docs/note.md
my folder/a report.txt
src/Report2.txt" -e md -e txt
check "folders with the word" "src/deep/config/" -t d config
check "files with the word" "config
src/deep/config/config.json" -t f config
check "links" "broken
docs/up" -t l
check "a word and a folder" "src/deep/lib.js" lib src
check "a pattern with a star" "src/app.js
src/deep/lib.js" '*.js'
check "depth" "report.pdf" -d 1 report
check "hidden too, .git never" ".secret/report.key
docs/annual-report.PDF
my folder/a report.txt
report.pdf
src/Report2.txt" -H report
check "nothing found" "" zzz
check "everything below a folder" "src/Report2.txt
src/app.js
src/deep/
src/deep/config/
src/deep/config/config.json
src/deep/lib.js" . src
for bad in "-t x" "-e" "-d x" "--wrong" "word nofolder" "a b c"; do
    rc=0; out=$("$F" $bad 2>&1) || rc=$?
    [ $rc -eq 2 ] || { echo "fd test: fd $bad must exit 2, got $rc: $out"; exit 1; }
    case "$out" in *panic*|*exception*) echo "fd test: $bad: $out"; exit 1 ;; esac
done
"$F" --help | grep -q "fd -e pdf" || { echo "fd test: help"; exit 1; }
if "$F" --help | awk 'length > 40 { bad = 1 } END { exit !bad }'; then echo "fd test: the help is wider than 40"; exit 1; fi
echo "fd test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
