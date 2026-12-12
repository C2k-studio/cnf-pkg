#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
"$PWD/_out/multi" --help 2>&1 | grep -q "Examples" || { echo "multi test: --help has examples"; exit 1; }
M="$PWD/_out/multi"
JP="$PWD/../jpty/_out/jpty"
[ "$("$M" --version)" = "multi $(cat VERSION)" ] || { echo "multi test: --version differs from VERSION"; exit 1; }
"$M" help | grep -q "multi new" || { echo "multi test: help"; exit 1; }
export HOME=$(mktemp -d); trap 'rm -rf "$HOME"; "$M" kill t1 >/dev/null 2>&1 || true; "$M" kill t2 >/dev/null 2>&1 || true' EXIT
rc=0; "$M" nothing >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "multi test: an unknown command is 2"; exit 1; }
rc=0; "$M" attach nosuch >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "multi test: attach to nothing is 1"; exit 1; }
[ "$("$M" ls)" = "no sessions (multi new)" ] || { echo "multi test: ls with none"; exit 1; }
rc=0; "$M" new -d -s "bad name" >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "multi test: a bad name is 2"; exit 1; }
# a session that goes on in the background; send and log
[ "$("$M" new -d -s t1 sh)" = t1 ] || { echo "multi test: new -d prints the name"; exit 1; }
[ "$("$M" ls)" = t1 ] || { echo "multi test: ls shows the session"; exit 1; }
rc=0; "$M" new -d -s t1 sh >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "multi test: the same name again is 1"; exit 1; }
"$M" send -n t1 echo from-send-1
i=0; while [ $i -lt 30 ]; do "$M" log t1 | grep -q "^from-send-1" && break; sleep 0.2; i=$((i+1)); done
"$M" log t1 | grep -q "^from-send-1" || { echo "multi test: send then log"; exit 1; }
# a command that ends: the session goes away by itself
"$M" new -d -s t2 sh -c 'echo quick; exit 0' >/dev/null 2>&1 || true
i=0; while [ $i -lt 30 ]; do [ "$("$M" ls | grep -c '^t2$')" = 0 ] && break; sleep 0.2; i=$((i+1)); done
[ "$("$M" ls | grep -c '^t2$')" = 0 ] || { echo "multi test: a session whose program ended must go away"; exit 1; }
# attach (needs jpty for a terminal): the old output is shown, typing works, Ctrl-B d leaves and the session stays
if [ -x "$JP" ]; then
  OUT=$( ( sleep 1.5; printf 'echo typed-in-attach\r'; sleep 0.8; printf '\002d'; sleep 0.8 ) | timeout 25 "$JP" -w 70 -h 20 "$M" attach t1 2>&1 | sed 's/\x1b\[[0-9;?]*[A-Za-z]//g' | tr -d '\r' || true)
  echo "$OUT" | grep -q "from-send-1" || { echo "multi test: attach shows what the session printed before"; exit 1; }
  echo "$OUT" | grep -q "typed-in-attach" || { echo "multi test: typing in attach"; exit 1; }
  echo "$OUT" | grep -q "multi: detached" || { echo "multi test: Ctrl-B d leaves"; exit 1; }
  [ "$("$M" ls)" = t1 ] || { echo "multi test: the session stays after Ctrl-B d"; exit 1; }
  "$M" log t1 | grep -q "typed-in-attach" || { echo "multi test: what was typed in attach is in the log"; exit 1; }
fi
"$M" kill t1
i=0; while [ $i -lt 30 ]; do [ "$("$M" ls)" = "no sessions (multi new)" ] && break; sleep 0.2; i=$((i+1)); done
[ "$("$M" ls)" = "no sessions (multi new)" ] || { echo "multi test: kill"; exit 1; }
echo "multi test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
