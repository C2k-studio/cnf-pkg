#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
T="$PWD/_out/task"
[ "$("$T" --version)" = "task $(cat VERSION)" ] || { echo "task test: --version differs from VERSION"; exit 1; }
"$T" --help >/dev/null || { echo "task test: --help"; exit 1; }
out=$("$T" list)
echo "$out" | grep -q "PID  *USER  *NI  *VIRT  *RES  *S  *%CPU  *%MEM  *TIME+  *NAME" || { echo "task test: no header: $out"; exit 1; }
echo "$out" | grep -q "^ *$$ " || { echo "task test: this shell ($$) is not in the list"; exit 1; }
# the phone groups: memory and cores
"$T" mem | grep -q "^memory  \[" || { echo "task test: task mem"; exit 1; }
"$T" mem --json | python3 -c "import json,sys; d=json.load(sys.stdin); assert d['total_kb']>0 and d['used_kb']>0" || { echo "task test: mem --json"; exit 1; }
"$T" cpu | grep -q "^cpu0 " || { echo "task test: task cpu"; exit 1; }
python3 test_app.py || exit 1
rc=0; "$T" --nothing >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "task test: a wrong option must fail with 2"; exit 1; }
# the old forms still work and say the new one
"$T" -n 1 2>&1 | grep -q "task list" || { echo "task test: the old  top -n 1  must name  task list"; exit 1; }
# the cpu is real: a busy program shows a number, not 0.0 (the measure needs two looks 0.3 s apart)
sh -c 'while :; do :; done' & BP=$!
sleep 0.5
"$T" list -f "while" -q 2>/dev/null | head -1 > /dev/null
CPU=$("$T" list --json | python3 -c "import json,sys; d=json.load(sys.stdin); print(max(x['cpu'] for x in d if x['pid']==$BP))")
kill $BP 2>/dev/null || true
python3 -c "import sys; sys.exit(0 if float('$CPU') > 20 else 1)" || { echo "task test: a busy program shows cpu $CPU (want over 20)"; exit 1; }
# flags: count, sort, filter, user, json, tree, links, quiet
[ "$("$T" list -n 3 -q | wc -l)" = 4 ] || [ "$("$T" list -n 3 -q | wc -l)" = 3 ] || { echo "task test: -n 3 -q gives the head and 3 rows or 3 rows"; exit 1; }
"$T" list --json | python3 -c "import json,sys; d=json.load(sys.stdin); assert len(d) > 0 and 'pid' in d[0] and 'command' in d[0]" || { echo "task test: --json is not JSON"; exit 1; }
"$T" list -s mem -n 5 --json | python3 -c "import json,sys; d=json.load(sys.stdin); k=[x['rss_kb'] for x in d]; assert k == sorted(k, reverse=True)" || { echo "task test: -s mem is not in order"; exit 1; }
"$T" list -s pid -r -n 5 --json | python3 -c "import json,sys; d=json.load(sys.stdin); k=[x['pid'] for x in d]; assert k == sorted(k, reverse=True)" || { echo "task test: -s pid -r is not in order"; exit 1; }
[ "$("$T" list -u nosuchuserxyz -q | wc -l)" = 0 ] || { echo "task test: -u with no such user must list nothing"; exit 1; }
"$T" list -f "$$" -q | grep -q "^ *$$ " || { echo "task test: -f PID finds the program"; exit 1; }
"$T" list -t -l | grep -q "PPID" || { echo "task test: -l shows the parent column"; exit 1; }
"$T" list -t --bfs -n 5 >/dev/null || { echo "task test: --bfs"; exit 1; }
# a name is read: a wrapper shows the program it starts, a path shows its last part
sh -c 'exec sleep 30' & SP=$!
sleep 0.3
"$T" list --json | python3 -c "import json,sys; d=json.load(sys.stdin); n=[x['name'] for x in d if x['pid']==$SP][0]; assert n.startswith('sleep'), n" || { echo "task test: the name of a program"; kill $SP 2>/dev/null; exit 1; }
# info and kill
"$T" info $$ | grep -q "^program $$ " || { echo "task test: info of this shell"; exit 1; }
rc=0; "$T" info 999999 >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "task test: info of a program that is not there must exit 1"; exit 1; }
"$T" kill $SP -y | grep -q "ended $SP" || { echo "task test: kill -y"; exit 1; }
sleep 0.3
if kill -0 $SP 2>/dev/null; then echo "task test: kill did not end the program"; exit 1; fi
# pages, words, a wrong command
"$T" help list | grep -q "^USAGE   task list" || { echo "task test: help list"; exit 1; }
"$T" kill --help | grep -q "^USAGE   task kill" || { echo "task test: kill --help"; exit 1; }
"$T" --words | grep -q "^cmd   info" || { echo "task test: --words"; exit 1; }
rc=0; got=$("$T" lst 2>&1) || rc=$?; [ "$rc" = 2 ] || { echo "task test: a wrong command must exit 2"; exit 1; }
case "$got" in *'unknown command "lst"'*'did you mean:  task list'*) ;; *) echo "task test: the message of a wrong command: $got"; exit 1 ;; esac
# live: the screen of its own is entered and left again, q leaves (needs jpty next door)
if [ -x ../jpty/_out/jpty ]; then
  OUT=$( ( sleep 1.5; printf 'q'; sleep 0.5 ) | timeout 20 ../jpty/_out/jpty -w 60 -h 15 "$T" 2>&1 | od -An -c | tr -d ' \n' || true)
  echo "$OUT" | grep -q '033\[?1049h' || { echo "task test: no screen of its own"; exit 1; }
  echo "$OUT" | grep -q '033\[?1049l' || { echo "task test: the old screen did not come back"; exit 1; }
fi
# keys: find a program by a part of its name, choose it with the arrows, end it with k and y (the process is gone afterwards)
if [ -x ../jpty/_out/jpty ]; then
  V=$(mktemp -d); trap 'kill $VP 2>/dev/null || true; rm -rf "$V"' EXIT
  cp "$(command -v sleep)" "$V/topvictim"; "$V/topvictim" 300 & VP=$!
  sleep 0.3
  FR=$( ( sleep 1.2; printf '/topvic'; sleep 0.4; printf '\r'; sleep 0.5; printf '\033[B'; sleep 0.4; printf '\033[A'; sleep 0.4; printf 'k'; sleep 0.5; printf 'n'; sleep 0.5; printf 'k'; sleep 0.4; printf 'y'; sleep 1.2; printf 'q'; sleep 0.5 ) | timeout 30 ../jpty/_out/jpty -w 70 -h 15 "$T" 2>&1 | od -An -c | tr -d ' \n' || true)
  echo "$FR" | grep -q 'find:topvic' || { echo "task test: the find line"; exit 1; }
  echo "$FR" | grep -q 'topvictim' || { echo "task test: the program found by a part of its name"; exit 1; }
  echo "$FR" | grep -q '?y/n' || { echo "task test: k asks first"; exit 1; }
  echo "$FR" | grep -q 'nothingended' || { echo "task test: n ends nothing"; exit 1; }
  sleep 0.3
  if kill -0 $VP 2>/dev/null; then echo "task test: k then y must end the program"; exit 1; fi
fi
echo "task test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
python3 "$(dirname "$0")/test_panel.py" "$PWD/_out/task" || { echo "task test: the panel"; exit 1; }
