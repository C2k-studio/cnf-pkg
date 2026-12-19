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
# fmt and lint (they call the compiler: skip when it is not on the PATH)
if command -v jexcmp >/dev/null 2>&1; then
  D=$(mktemp -d); printf 'i64 main() {   \n\n\n\n    i64 unused = 1;\n    return 0;\t\n}\n' > "$D/a.jex"
  ( cd "$D"
    rc=0; "$J" fmt -c a.jex >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "jex test: fmt -c must say 1 for a file that would change (got $rc)"; exit 1; }
    "$J" fmt >/dev/null 2>&1; "$J" fmt -c || { echo "jex test: fmt must leave a formatted file"; exit 1; }
    out=$("$J" lint a.jex); echo "$out" | grep -q "0 errors, 1 warnings" || { echo "jex test: lint count: $out"; exit 1; }
    rc=0; "$J" lint a.jex --strict >/dev/null || rc=$?; [ "$rc" = 1 ] || { echo "jex test: lint --strict must fail on a warning"; exit 1; }
    rc=0; "$J" lint >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "jex test: lint with no file must exit 2"; exit 1; } )
  rm -rf "$D"
fi
# config: show, get, set (a new key, a changed key, a new section)
D=$(mktemp -d); printf '[makej]\nout = "_out"\n\n[program.hello]\nmain = "src/hello.jex"\n' > "$D/makej"
( cd "$D"
  [ "$("$J" config get makej.out)" = "_out" ] || { echo "jex test: config get"; exit 1; }
  "$J" config set program.hello.flags -O >/dev/null; [ "$("$J" config get program.hello.flags)" = "-O" ] || { echo "jex test: config set a new key"; exit 1; }
  "$J" config set makej.out build >/dev/null; [ "$("$J" config get makej.out)" = "build" ] || { echo "jex test: config set a changed key"; exit 1; }
  "$J" config set step.test.run "sh t.sh" >/dev/null; [ "$("$J" config get step.test.run)" = "sh t.sh" ] || { echo "jex test: config set a new section"; exit 1; }
  grep -q '^main = "src/hello.jex"$' makej || { echo "jex test: config set must keep the other lines"; exit 1; }
  "$J" config show | grep -q "program.hello.flags = -O" || { echo "jex test: config show"; exit 1; }
  rc=0; "$J" config get nothing.here >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "jex test: config get of a missing key must exit 1 (got $rc)"; exit 1; }
  rc=0; "$J" config frob >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "jex test: config with a wrong word must exit 2"; exit 1; } )
rm -rf "$D"
echo "jex test: ok"
