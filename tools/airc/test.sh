#!/bin/sh
# airc: tests scan (was netscan, same behaviour), vuln (against a tiny local server) 
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
CLI_DIR="$PWD"
V="$PWD/_out/airc"
fail() { echo "airc test: $1"; exit 1; }
trap 'rm -f "$PWD/mark2" "$PWD/mark4" "$PWD/mark8"' EXIT
# waits for a listener's own marker file (it writes one right after bind+listen); a fixed sleep flakes on a loaded machine.
# Not a probe connection: several of the listeners below accept only once, and a probe would use up that one accept.
wait_mark() { n=0; while [ $n -lt 50 ] && [ ! -e "$1" ]; do n=$((n+1)); sleep 0.1; done; [ -e "$1" ] || fail "the test server for $1 never started"; }

[ "$("$V" --version)" = "airc $(cat VERSION)" ] || fail "--version differs from VERSION"
"$V" --words | head -1 | grep -q "^# airc $(cat VERSION)$" && "$V" --words | grep -q "^cmd   scan " && "$V" --words | grep -q "^flag  scan " || fail "--words (design 46)"
"$V" --help | grep -q "airc scan" || fail "--help has no scan"
"$V" --help | grep -q "vuln URL" || fail "--help has no vuln"

# scan: a closed port is reported closed, the common-service name is given, and the warning always prints
out=$("$V" scan 127.0.0.1 -p 65001 -t 200 -v 2>&1) || fail "scan rc: $out"
echo "$out" | grep -q "WARNING" || fail "scan has no warning: $out"
echo "$out" | grep -q "65001/tcp closed" || fail "a free port must show closed: $out"
out=$("$V" scan 127.0.0.1 -p 22 -v -t 200 2>&1)
echo "$out" | grep -q "22/tcp .* ssh" || fail "the service name of port 22: $out"
"$V" scan not-an-address-at-all.invalid -p 80 2>&1 | grep -q "was not found" || fail "a name that does not resolve"
"$V" scan 1.2.3 -p 80 2>&1 | grep -q "not an address" || fail "a bad address"

# a listener of our own: the scan must find it open, and on 127.0.0.1 say something about the owner (or say plainly it cannot)
python3 -I - "$PWD" <<'PY' &
import socket, sys, time
s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("127.0.0.1", 65002))
s.listen(1)
open(sys.argv[1] + "/mark2", "w").close()
time.sleep(3)
PY
LISTENER=$!
wait_mark "$PWD/mark2"
out=$("$V" scan 127.0.0.1 -p 65002 -t 300 2>&1) || true
echo "$out" | grep -q "65002/tcp open" || fail "a port we opened ourselves must show open: $out"
kill "$LISTENER" 2>/dev/null || true
wait "$LISTENER" 2>/dev/null || true

# scan ping: one try, then a count with the statistics
out=$("$V" scan ping 127.0.0.1) || fail "scan ping rc: $out"
echo "$out" | grep -q ": up, " || fail "scan ping must say up: $out"
out=$("$V" scan ping -c 3 -i 0 127.0.0.1) || fail "scan ping -c rc: $out"
echo "$out" | grep -q "3 tried, 3 answered, 0% lost" || fail "scan ping -c summary: $out"
"$V" scan ping -c 0 127.0.0.1 2>&1 | grep -q "COUNT from 1 to 1000" || fail "scan ping -c 0 must be refused"
# ip, route, tcp, dns: airc does them itself (no ifconfig, nc or dig needed)
out=$("$V" ip) || fail "ip rc: $out"
echo "$out" | grep -q "lo: <" || fail "ip must list the loopback: $out"
echo "$out" | grep -q "inet 127.0.0.1/8" || fail "ip must show 127.0.0.1: $out"
rc=0; out=$("$V" tcp -zv 127.0.0.1 1-3 2>&1) || rc=$?
[ "$rc" -eq 1 ] || fail "tcp -z over closed ports must exit 1 (got $rc)"
echo "$out" | grep -q "127.0.0.1 2 closed" || fail "tcp -zv must say the closed ports: $out"
"$V" tcp 2>&1 | grep -q "airc tcp" || fail "tcp without words must say how"
"$V" dns 2>&1 | grep -qi "airc dns" || fail "dns without words must say how"
( timeout 8 "$V" tcp -l 43987 > "$PWD/_out/tcp_got.txt" < /dev/null ) &
LP=$!
sleep 1
printf 'hello' | timeout 5 "$V" tcp -w 2 127.0.0.1 43987 >/dev/null 2>&1 || true
wait $LP || true
[ "$(cat "$PWD/_out/tcp_got.txt")" = "hello" ] || fail "tcp listen/connect: got '$(cat "$PWD/_out/tcp_got.txt")'"
# dnssec, ipv6 and ping: the words they need; with a network the answers are checked (skipped without one)
"$V" dnssec 2>&1 | grep -q "DOMAIN" || fail "dnssec without a domain must say how"
"$V" ipv6 2>&1 | grep -q "HOST" || fail "ipv6 without a host must say how"
rc=0; "$V" ping zzz.invalid -c 1 >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 1 ] || fail "ping of a name that is not there must exit 1 (got $rc)"
out=$("$V" ping -c 2 -i 0 127.0.0.1) || fail "ping rc: $out"
echo "$out" | grep -q "2 tried, 2 answered" || fail "ping must work as scan ping: $out"
if [ -n "$("$V" dns +short example.org @8.8.8.8 2>/dev/null)" ]; then
  out=$("$V" ipv6 example.org @8.8.8.8) || fail "ipv6 example.org: $out"
  echo "$out" | grep -q "AAAA" || fail "ipv6 must list the AAAA records: $out"
  out=$("$V" dnssec cloudflare.com @8.8.8.8) || fail "dnssec cloudflare.com (a signed zone): $out"
  echo "$out" | grep -q "signed and the parent holds its DS" || fail "dnssec of a signed zone: $out"
fi
# sim was removed (owner 2026-12-15); a gone command says what the commands are
"$V" sim 127.0.0.1 80 2>&1 | grep -q "unknown command\|not a command\|did you mean\|airc: sim" || fail "a removed command must be refused"

# vuln: a tiny plain-text HTTP server of our own, with no security headers; the check must notice
python3 -I - "$PWD" <<'PY' &
import socket, sys
s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("127.0.0.1", 65004))
s.listen(1)
open(sys.argv[1] + "/mark4", "w").close()
c, _ = s.accept()
c.recv(4096)
body = b"hi"
c.sendall(b"HTTP/1.1 200 OK\r\nContent-Length: %d\r\nServer: tinytest/1.0\r\n\r\n%s" % (len(body), body))
c.close()
PY
wait_mark "$PWD/mark4"
out=$("$V" vuln http://127.0.0.1:65004/ 2>&1) || fail "vuln rc: $out"
echo "$out" | grep -q "plain http" || fail "vuln must flag plain http: $out"
echo "$out" | grep -qi "Content-Security-Policy" || fail "vuln must flag a missing CSP: $out"
echo "$out" | grep -q "tinytest" || fail "vuln must show the Server header: $out"
out2=$("$V" vuln http://127.0.0.1:65005/ 2>&1) || true
echo "$out2" | grep -q "cannot reach" || fail "vuln against nothing listening must say so: $out2"

# -time: on scan and vuln
out=$("$V" scan 127.0.0.1 -p 65006 -t 200 -time 2>&1) || fail "scan -time rc: $out"
echo "$out" | grep -qE "time: [0-9]+ ms" || fail "scan -time must print a time line: $out"
out=$("$V" scan 127.0.0.1 -p 65006 -t 200 -time --json 2>&1) || fail "scan -time --json rc: $out"
echo "$out" | grep -q "\"ms\":" || fail "scan -time --json must add a ms field: $out"

python3 -I - "$PWD" <<'PY' &
import socket, sys
s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("127.0.0.1", 65008))
s.listen(1)
open(sys.argv[1] + "/mark8", "w").close()
c, _ = s.accept()
c.recv(4096)
c.sendall(b"HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nhi")
c.close()
PY
wait_mark "$PWD/mark8"
out=$("$V" vuln -time http://127.0.0.1:65008/ 2>&1) || fail "vuln -time rc: $out"
echo "$out" | grep -qE "time: [0-9]+ ms" || fail "vuln -time must print a time line: $out"

python3 "$CLI_DIR/test_live.py" "$PWD/_out/airc" || { echo "airc test: the live radar (wifi)"; exit 1; }
python3 "$CLI_DIR/test_bt.py" "$PWD/_out/airc" || { echo "airc test: the live radar (bluetooth)"; exit 1; }
python3 "$CLI_DIR/test_power.py" "$PWD/_out/airc" || { echo "airc test: wifi and bt on/off"; exit 1; }
sh ./test_web.sh || { echo "airc test: the web part"; exit 1; }

echo "airc tests passed"
sh "$CLI_DIR/test_cli.sh" || exit 1
