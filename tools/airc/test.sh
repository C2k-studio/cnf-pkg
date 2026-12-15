#!/bin/sh
# airc: tests scan (was netscan, same behaviour), vuln (against a tiny local server) and sim (safety gate + a real local load test)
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
"$V" --help | grep -q "airc sim" || fail "--help has no sim"
"$V" --help | grep -q "airc vuln" || fail "--help has no vuln"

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

# sim: refuses a public address, accepts a private one, and the count is capped
"$V" sim 93.184.216.34 80 2>&1 | grep -q "only runs against a loopback or private address" || fail "sim must refuse a public address"
"$V" sim 10.1.2.3 80 -n 0 2>&1 | grep -q "safety cap" || fail "sim must refuse a bad count"
"$V" sim 10.1.2.3 80 -n 99999 2>&1 | grep -q "safety cap" || fail "sim must refuse a count over the cap"
out=$("$V" sim 127.0.0.1 65003 -n 10 --threads 5 -t 150 2>&1) || fail "sim rc: $out"
echo "$out" | grep -q "refused: 10" || fail "sim against a closed port: $out"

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

# -time: on scan, vuln and sim
out=$("$V" scan 127.0.0.1 -p 65006 -t 200 -time 2>&1) || fail "scan -time rc: $out"
echo "$out" | grep -qE "time: [0-9]+ ms" || fail "scan -time must print a time line: $out"
out=$("$V" scan 127.0.0.1 -p 65006 -t 200 -time --json 2>&1) || fail "scan -time --json rc: $out"
echo "$out" | grep -q "\"ms\":" || fail "scan -time --json must add a ms field: $out"
out=$("$V" sim 127.0.0.1 65007 -n 10 --threads 5 -t 150 -time 2>&1) || fail "sim -time rc: $out"
echo "$out" | grep -qE "average: [0-9]+ ms per connection" || fail "sim -time must print an average: $out"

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
sh ./test_web.sh || { echo "airc test: the web part"; exit 1; }

echo "airc tests passed"
sh "$CLI_DIR/test_cli.sh" || exit 1
