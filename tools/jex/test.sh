#!/bin/sh
# jex: --version, help lines of at most 38 characters, lib list works against a mirror of the index, a wrong command fails
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
[ "$(./_out/jex --version)" = "jex $(cat VERSION)" ] || { echo "jex test: --version differs from VERSION"; exit 1; }
./_out/jex --words | head -1 | grep -q "^# jex $(cat VERSION)$" && ./_out/jex --words | grep -q "^cmd   install " || { echo "jex test: --words (design 46)"; exit 1; }
long=$(./_out/jex help | awk 'length($0) > 38' | wc -l)
[ "$long" = 0 ] || { echo "jex test: a line of help is longer than 38 characters"; exit 1; }
J="$PWD/_out/jex"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cd "$T"
printf 'demo 1.0 file://%s/demo.j %s\n' "$T" "$(printf 'int x;\n' > demo.j; sha256sum demo.j | cut -d' ' -f1)" > index.txt
HOME="$T" JGET_INDEX="file://$T/index.txt" "$J" lib list >/dev/null 2>&1 || true
X() { HOME="$T" JGET_INDEX="file://$T/index.txt" "$J" "$@" > "$T/o" 2>&1; }
jbad() { echo "jex test: $1:"; cat "$T/o"; exit 1; }
X list || jbad "list"; grep -q demo "$T/o" || jbad "list shows the library"
X install demo || jbad "install"; X installed || jbad "installed"; grep -qx demo "$T/o" || jbad "installed shows demo"
X list; grep -q '\*.*demo' "$T/o" || jbad "list marks the one here"
X remove demo || jbad "remove"; X installed; grep -qx demo "$T/o" && jbad "removed"
X lib install demo || jbad "lib install (the long words)"; X lib remove demo || jbad "lib remove"
"$J" nothing >/dev/null 2>&1 && { echo "jex test: a wrong command must fail"; exit 1; }
# docs/CLI-STANDARD.md: a page for every command (help X equals X --help), a wrong command is marked with the word that was meant (exit 2)
for c in install remove list installed lib update doctor; do
    "$J" help $c > "$T/h1.txt" 2>&1 || { echo "jex test: help $c does not exit 0"; exit 1; }
    "$J" $c --help > "$T/h2.txt" 2>&1 || { echo "jex test: $c --help does not exit 0"; exit 1; }
    cmp -s "$T/h1.txt" "$T/h2.txt" || { echo "jex test: help $c differs from $c --help"; exit 1; }
    grep -q "^USAGE" "$T/h1.txt" || { echo "jex test: the page of $c has no USAGE"; exit 1; }
done
rc=0; got=$("$J" instll 2>&1) || rc=$?
[ "$rc" = 2 ] || { echo "jex test: a wrong command must exit 2 (got $rc)"; exit 1; }
case "$got" in *'unknown command "instll"'*'^^^^^^'*'did you mean:  jex install'*) ;; *) echo "jex test: the message of a wrong command: $got"; exit 1 ;; esac
rc=0; "$J" help nosuch >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || { echo "jex test: help of a page that does not exist must exit 2"; exit 1; }
# search, info (with the table of docs/README.md next to the index), update, new, publish (owner, 2026-12-20)
mkdir docs
printf '| Library | Version | What |\n|---|---|---|\n| [`<demo>`](demo.md) | 1.0 | a demonstration of counting bytes |\n' > docs/README.md
X search byte || jbad "search"; grep -q "demo" "$T/o" && grep -q "counting bytes" "$T/o" || jbad "search finds a word of the description"
rc=0; X search nothingmatches || rc=$?; [ "$rc" = 1 ] || jbad "search with no hit must exit 1"
X info demo || jbad "info"; grep -q "what       a demonstration" "$T/o" && grep -q "use        #import <demo>" "$T/o" && grep -q "sha256" "$T/o" || jbad "info says what, use and sha256"
rc=0; X info nosuchlib || rc=$?; [ "$rc" = 1 ] || jbad "info of an unknown library must exit 1"
X install demo || jbad "install"; X update || jbad "update"; grep -q "cnf update jexcmp" "$T/o" || jbad "update says where the compiler is updated"
X new mylib || jbad "new"; [ -f mylib/mylib.j ] && [ -f mylib/test_mylib.jex ] && [ -f mylib/README.md ] || jbad "new writes three files"
rc=0; X new mylib || rc=$?; [ "$rc" = 1 ] || jbad "new on an existing folder must exit 1"
rc=0; X new Bad-Name || rc=$?; [ "$rc" = 2 ] || jbad "a bad name must exit 2"
rc=0; (cd mylib && HOME="$T" "$J" publish > "$T/o" 2>&1) || rc=$?
if command -v jexcmp >/dev/null 2>&1 || [ -n "${JCMP:-}" ]; then
    [ "$rc" = 0 ] && grep -q "ok    the test builds" "$T/o" || jbad "publish of a new library (with the compiler)"
fi
printf '// mylib broken\n' > mylib/mylib.j
rc=0; (cd mylib && HOME="$T" "$J" publish > "$T/o" 2>&1) || rc=$?; [ "$rc" = 1 ] && grep -q "FAIL" "$T/o" || jbad "publish of a broken header must fail"
# jex test: a library test on the phone (and on simucli when it is here); a wrong .out must fail
if command -v jexcmp >/dev/null 2>&1; then
    mkdir -p tl && printf '#import <stdlib>\ni64 main() { jout << 6 * 7 << "\\n"; return 0; }\n' > tl/test_a.jex
    printf '42\n' > tl/test_a.out
    rc=0; "$J" test tl --phone > "$T/o" 2>&1 || rc=$?; [ "$rc" = 0 ] && grep -q "1 test(s) ok" "$T/o" || jbad "jex test of a good test"
    printf '43\n' > tl/test_a.out
    rc=0; "$J" test tl --phone > "$T/o" 2>&1 || rc=$?; [ "$rc" = 1 ] && grep -q "FAIL" "$T/o" || jbad "jex test of a wrong .out must fail"
fi
echo "jex test: ok"
