#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
N="$PWD/_out/nc"
[ "$("$N" --version)" = "nc $(cat VERSION)" ] || { echo "nc test: --version differs from VERSION"; exit 1; }
"$N" --help >/dev/null || { echo "nc test: --help"; exit 1; }
rc=0; "$N" --nothing >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "nc test: a wrong option must fail with 2"; exit 1; }
rc=0; "$N" 127.0.0.1 >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "nc test: a missing port must fail with 2"; exit 1; }
# a server of python that answers "pong" to what it receives (an echo with a prefix)
PF=$(mktemp)
python3 -I -c "
import socket,sys
s=socket.socket(); s.bind(('127.0.0.1',0)); s.listen(5)
open(sys.argv[1],'w').write(str(s.getsockname()[1]))
for _ in range(2):
    c,_=s.accept(); d=c.recv(100)
    if d: c.sendall(b'pong:'+d)
    c.close()" "$PF" &
PID=$!
i=0; while [ ! -s "$PF" ] && [ $i -lt 50 ]; do sleep 0.1; i=$((i+1)); done
P=$(cat "$PF")
"$N" -z 127.0.0.1 "$P" >/dev/null || { echo "nc test: -z on an open port"; kill $PID 2>/dev/null; exit 1; }
OUT=$(printf 'ping' | timeout 10 "$N" -w 3 127.0.0.1 "$P")
kill $PID 2>/dev/null || true; rm -f "$PF"
[ "$OUT" = "pong:ping" ] || { echo "nc test: the answer was: $OUT"; exit 1; }
rc=0; "$N" -z 127.0.0.1 1 >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "nc test: -z on a closed port must be 1"; exit 1; }
# listen: nc -l waits, a client (our own nc) sends a line, it comes out on the screen of the listener
P2=$(python3 -I -c "
import socket; s=socket.socket(); s.bind(('127.0.0.1',0)); print(s.getsockname()[1]); s.close()")
( timeout 10 "$N" -l "$P2" > "$PWD/_out/got.txt" < /dev/null ) &
LP=$!
sleep 1
printf 'hello' | timeout 5 "$N" -w 2 127.0.0.1 "$P2" >/dev/null 2>&1 || true
wait $LP || true
[ "$(cat "$PWD/_out/got.txt")" = "hello" ] || { echo "nc test: listen got: $(cat "$PWD/_out/got.txt")"; exit 1; }
# -zv together, a range of ports with -z, -v says what happens
rc=0; out=$("$N" -zv 127.0.0.1 1-3 2>&1) || rc=$?; [ "$rc" -eq 1 ] || { echo "nc test: a range with no open port must exit 1"; exit 1; }
echo "$out" | grep -q "127.0.0.1 2 closed" || { echo "nc test: -v must say closed ports: $out"; exit 1; }
"$N" -z 127.0.0.1 5-1 2>&1 | grep -q "a range like" || { echo "nc test: a bad range must be refused"; exit 1; }
echo "nc test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
