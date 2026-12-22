#!/bin/sh
# whois test: two fake servers (RFC 3912: the client sends the name and CRLF, the server answers and closes); A names B by "refer:", B gives the answer.
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
W="$PWD/_out/whois"
[ "$("$W" --version)" = "whois $(cat VERSION)" ] || { echo "whois test: --version"; exit 1; }
"$W" --help > /dev/null || { echo "whois test: --help"; exit 1; }
"$W" --words | head -1 | grep -q "^# whois $(cat VERSION)$" || { echo "whois test: --words: the first line"; exit 1; }
rc=0; "$W" --nope x 2>/dev/null || rc=$?; [ "$rc" = 2 ] || { echo "whois test: a wrong option must exit 2, got $rc"; exit 1; }
rc=0; "$W" 2>/dev/null >/dev/null || rc=$?; [ "$rc" = 0 ] || { echo "whois test: no words prints the help, rc $rc"; exit 1; }
rc=0; "$W" -h 127.0.0.1 2>/dev/null || rc=$?; [ "$rc" = 2 ] || { echo "whois test: no name must exit 2, got $rc"; exit 1; }
T=$(mktemp -d); trap 'kill $PA $PB 2>/dev/null || true; rm -rf "$T"' EXIT
python3 - "$T" <<'PY' &
import socketserver, sys, threading
T = sys.argv[1]
class H(socketserver.StreamRequestHandler):
    def handle(self):
        q = self.rfile.readline()
        open(T + '/q_%d' % self.server.server_address[1], 'wb').write(q)
        self.wfile.write(self.server.reply(q))
def serve(reply, name):
    s = socketserver.TCPServer(('127.0.0.1', 0), H); s.reply = reply
    open(T + '/' + name, 'w').write(str(s.server_address[1]))
    threading.Thread(target=s.serve_forever, daemon=True).start()
    return s
b = serve(lambda q: b'Domain Name: EXAMPLE.TEST\nRegistrar: Fake Registrar\n', 'portB')
import time
while True:
    try:
        pb = open(T + '/portB').read(); break
    except Exception: time.sleep(0.05)
serve(lambda q: ('%% the registry says\nrefer:   127.0.0.1:%s\n' % pb).encode(), 'portA')
open(T + '/ready', 'w').write('1')
time.sleep(60)
PY
PA=$!; PB=$PA
i=0; while [ ! -f "$T/ready" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i+1)); done
PORTA=$(cat "$T/portA"); PORTB=$(cat "$T/portB")
out=$("$W" -h 127.0.0.1:$PORTA example.test)
printf '%s\n' "$out" | grep -q "^Registrar: Fake Registrar$" || { echo "whois test: the referral was not followed: $out"; exit 1; }
[ "$(cat "$T/q_$PORTA")" = "$(printf 'example.test\r')" ] || { echo "whois test: the question must be the name and CRLF"; exit 1; }
[ -f "$T/q_$PORTB" ] || { echo "whois test: the second server was not asked"; exit 1; }
out=$("$W" -h 127.0.0.1 -p $PORTA --no-refer example.test)
printf '%s\n' "$out" | grep -q "^refer:   127.0.0.1:$PORTB$" || { echo "whois test: --no-refer must print the first answer: $out"; exit 1; }
printf '%s\n' "$out" | grep -q "Registrar" && { echo "whois test: --no-refer asked the second server"; exit 1; }
rc=0; "$W" -h 127.0.0.1:1 example.test 2>"$T/err" >/dev/null || rc=$?
[ "$rc" = 1 ] || { echo "whois test: no connection must exit 1, got $rc"; exit 1; }
grep -q "cannot connect to 127.0.0.1" "$T/err" || { echo "whois test: the message of a refused connection: $(cat "$T/err")"; exit 1; }
echo "whois test: ok"
