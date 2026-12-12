#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
D="$PWD/_out/dig"
[ "$("$D" --version)" = "dig $(cat VERSION)" ] || { echo "dig test: --version differs from VERSION"; exit 1; }
"$D" --help >/dev/null || { echo "dig test: --help"; exit 1; }
rc=0; "$D" --nothing >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "dig test: a wrong option must fail with 2"; exit 1; }
rc=0; "$D" x.test BADTYPE >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "dig test: a wrong type must fail with 2"; exit 1; }
# a name server of python on this machine: it answers A, AAAA, MX, TXT (names packed with pointers) and NXDOMAIN for the name "no.test"
PF=$(mktemp)
python3 -I - "$PF" <<'PY' &
import socket, struct, sys
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.bind(('127.0.0.1', 0))
open(sys.argv[1], 'w').write(str(s.getsockname()[1]))
s.settimeout(15)
def name(n): return b''.join(bytes([len(l)]) + l.encode() for l in n.rstrip('.').split('.')) + b'\0'
for _ in range(8):
    try: q, addr = s.recvfrom(512)
    except Exception: break
    i = 12; labels = []
    while q[i]: labels.append(q[i+1:i+1+q[i]].decode()); i += 1 + q[i]
    qname = '.'.join(labels); qtype = struct.unpack('>H', q[i+1:i+3])[0]; question = q[12:i+5]
    if qname == 'no.test':
        s.sendto(q[:2] + b'\x81\x83' + q[4:6] + b'\0\0\0\0\0\0' + question, addr); continue
    ans = b''; n = 0
    def rr(t, data, ttl=60):
        return b'\xc0\x0c' + struct.pack('>HHIH', t, 1, ttl, len(data)) + data
    if qtype == 1: ans += rr(1, bytes([192, 0, 2, 7])); n += 1
    if qtype == 28: ans += rr(28, bytes([0x20, 0x01, 0x0d, 0xb8] + [0] * 11 + [1])); n += 1
    if qtype == 15: ans += rr(15, struct.pack('>H', 10) + b'\x04mail\xc0\x0c'); n += 1
    if qtype == 16: ans += rr(16, b'\x0bhello world'); n += 1
    s.sendto(q[:2] + b'\x81\x80' + q[4:6] + struct.pack('>H', n) + b'\0\0\0\0' + question + ans, addr)
PY
i=0; while [ ! -s "$PF" ] && [ $i -lt 50 ]; do sleep 0.1; i=$((i+1)); done
P=$(cat "$PF"); S="@127.0.0.1 -p $P -t 3"
[ "$("$D" +short host.test $S)" = "192.0.2.7" ] || { echo "dig test: A: $("$D" +short host.test $S)"; exit 1; }
[ "$("$D" +short host.test AAAA $S)" = "2001:db8:0:0:0:0:0:1" ] || { echo "dig test: AAAA: $("$D" +short host.test AAAA $S)"; exit 1; }
[ "$("$D" +short host.test MX $S)" = "10 mail.host.test." ] || { echo "dig test: MX: $("$D" +short host.test MX $S)"; exit 1; }
[ "$("$D" +short host.test TXT $S)" = '"hello world"' ] || { echo "dig test: TXT: $("$D" +short host.test TXT $S)"; exit 1; }
"$D" host.test $S | grep -q "host.test.  60  IN  A  192.0.2.7" || { echo "dig test: the long form"; exit 1; }
rc=0; "$D" no.test $S 2>&1 | grep -q "NXDOMAIN" || { echo "dig test: NXDOMAIN"; exit 1; }
rc=0; "$D" no.test $S >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "dig test: NXDOMAIN must exit 1"; exit 1; }
echo "dig test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
