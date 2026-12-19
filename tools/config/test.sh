#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null 2>&1
P="$PWD/_out/config"
[ "$("$P" --version)" = "config $(cat VERSION)" ] || { echo "config test: --version differs from VERSION"; exit 1; }
"$P" --help | grep -q "^USAGE" || { echo "config test: --help has no USAGE"; exit 1; }
"$P" --words | grep -q "^cmd" || { echo "config test: --words"; exit 1; }
D=$(mktemp -d); printf '[makej]\nout = "_out"\n\n[program.hello]\nmain = "src/hello.jex"\n' > "$D/makej"
( cd "$D"
  [ "$("$P" get makej.out)" = "_out" ] || { echo "config test: get"; exit 1; }
  "$P" set program.hello.flags -O >/dev/null; [ "$("$P" get program.hello.flags)" = "-O" ] || { echo "config test: set a new key"; exit 1; }
  "$P" set makej.out build >/dev/null; [ "$("$P" get makej.out)" = "build" ] || { echo "config test: set a changed key"; exit 1; }
  "$P" set step.test.run "sh t.sh" >/dev/null; [ "$("$P" get step.test.run)" = "sh t.sh" ] || { echo "config test: set a new section"; exit 1; }
  grep -q '^main = "src/hello.jex"$' makej || { echo "config test: the other lines must stay"; exit 1; }
  "$P" show | grep -q "program.hello.flags = -O" || { echo "config test: show"; exit 1; }
  rc=0; "$P" get nothing.here >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "config test: a missing key must exit 1 (got $rc)"; exit 1; }
  "$P" shw 2>&1 | grep -q "did you mean:  config show" || { echo "config test: a wrong word must say what was meant"; exit 1; }
  rc=0; "$P" frob >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "config test: a wrong word must exit 2 (got $rc)"; exit 1; } )
rm -rf "$D"
echo "config test: ok"
