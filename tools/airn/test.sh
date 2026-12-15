#!/bin/sh
# airn: a small server of python (server.py) answers; a pretend cmf (fake_app.py) takes the window
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
CLI_DIR="$PWD"
M="$PWD/_out/airn"; F="$PWD/fake_app.py"
[ "$("$M" --version)" = "airn $(cat VERSION)" ] || { echo "airn test: --version differs from VERSION"; exit 1; }
"$M" --words | head -1 | grep -q "^# airn $(cat VERSION)$" && "$M" --words | grep -q "^cmd   get " || { echo "airn test: --words (design 46)"; exit 1; }
"$M" --help >/dev/null || { echo "airn test: --help"; exit 1; }
T=$(mktemp -d); trap 'kill $SPID $SERVEPID 2>/dev/null || true; rm -rf "$T"' EXIT
SPID=
python3 -I server.py > "$T/port" &
SPID=$!
i=0; while [ ! -s "$T/port" ]; do i=$((i+1)); [ $i -lt 100 ] || { echo "airn test: no server"; exit 1; }; sleep 0.05; done
U="http://127.0.0.1:$(cat "$T/port")"
fail() { echo "airn test: $1"; echo "$out"; exit 1; }
has() { echo "$out" | grep -qF -- "$1" || fail "wanted: $1"; }
hasnt() { echo "$out" | grep -qF -- "$1" && fail "not wanted: $1" || true; }
# ---- get
out=$("$M" get "$U/ok") || fail "get"; [ "$out" = "ok body" ] || fail "the body"
out=$("$M" get -i "$U/ok") || fail "get -i"; has "HTTP/1.1 200"; has "Content-Type: text/plain"; has "ok body"
out=$("$M" get "$U/redir") || fail "get follows"; [ "$out" = "ok body" ] || fail "a redirect is followed"
out=$("$M" get -i --no-follow "$U/redir") || fail "no-follow"; has "302"; has "Location: /ok"
rc=0; out=$("$M" get "$U/missing" 2>&1) || rc=$?; [ $rc = 1 ] || fail "a 404 gives 1 ($rc)"; has "404"
out=$("$M" get -H "X-T: yes" "$U/ok") || fail "get with a header"
# ---- post
out=$("$M" post "$U/echo" 'a=1&b=2' -H "X-T: yes") || fail "post"; has '"body": "a=1&b=2"'; has '"x": "yes"'; has '"method": "POST"'
out=$("$M" post --json "$U/echo" '{"k":1}') || fail "post json"; has 'application/json'
printf 'from a file' > "$T/data.txt"; out=$("$M" post "$U/echo" "@$T/data.txt") || fail "post @file"; has '"body": "from a file"'
# ---- errors
rc=0; out=$("$M" get "http://127.0.0.1:1/" 2>&1) || rc=$?; [ $rc = 1 ] || fail "a server that is not there"
rc=0; out=$("$M" get "ftp://x/y" 2>&1) || rc=$?; [ $rc = 2 ] || fail "a kind of address that is not taken"
rc=0; out=$("$M" get 2>&1) || rc=$?; [ $rc = 2 ] || fail "get without an address"
rc=0; out=$("$M" nonsense 2>&1) || rc=$?; [ $rc = 2 ] || fail "an unknown word"
# ---- serve (it was the tool serve)
SERVEPID=
mkdir -p "$T/www/sub dir" "$T/www/page"
printf '<h1>home</h1>' > "$T/www/page/index.html"
printf 'hello file\n' > "$T/www/a.txt"
printf 'with space\n' > "$T/www/sub dir/b #1.txt"
printf '<x>' > "$T/www/<odd>&.txt"
head -c 300000 /dev/urandom > "$T/www/big.bin"
: > "$T/www/empty.css"
printf 'SECRET' > "$T/secret.txt"
ln -s ../secret.txt "$T/www/out-link"
ln -s a.txt "$T/www/in-link"
mkfifo "$T/www/pipe"
"$M" serve "$T/www" -p 0 > "$T/log" 2>&1 &
SERVEPID=$!
i=0; while ! grep -q 'http://' "$T/log" 2>/dev/null; do i=$((i+1)); [ $i -lt 100 ] || { echo "airn test (serve): no address was printed"; cat "$T/log"; exit 1; }; sleep 0.05; done
PORT=$(sed -n 's|.*http://localhost:\([0-9]*\)/.*|\1|p' "$T/log" | head -1)
timeout 60 python3 -I - "$PORT" "$T/www" <<'PY' || { echo "airn test (serve): the client failed"; cat "$T/log"; exit 1; }
import socket, sys
port, www = int(sys.argv[1]), sys.argv[2]
def ask(line, extra=b''):
    s = socket.create_connection(('127.0.0.1', port), timeout=10)
    s.sendall(line.encode() + b' HTTP/1.1\r\nHost: x\r\n\r\n' if not extra else extra)
    d = b''
    while True:
        p = s.recv(65536)
        if not p: break
        d += p
    s.close()
    head, _, body = d.partition(b'\r\n\r\n')
    lines = head.decode().split('\r\n')
    h = {k.lower(): v.strip() for k, _, v in (l.partition(':') for l in lines[1:])}
    return int(lines[0].split()[1]), h, body
def check(name, ok):
    if not ok: print('FAIL', name); sys.exit(1)
# an idle connection (a browser that opens one ahead) must not stop the others
idle = socket.create_connection(('127.0.0.1', port), timeout=10)
c, h, b = ask('GET /a.txt'); check('a file', c == 200 and b == b'hello file\n')
check('its length', h['content-length'] == '11')
check('its type', h['content-type'] == 'text/plain; charset=utf-8')
c, h, b = ask('GET /big.bin?x=1'); check('a big binary file, a query', c == 200 and b == open(www + '/big.bin', 'rb').read())
check('binary type', h['content-type'] == 'application/octet-stream')
c, h, b = ask('GET /empty.css'); check('an empty file', c == 200 and b == b'' and h['content-type'].startswith('text/css'))
c, h, b = ask('GET /sub%20dir/b%20%231.txt'); check('encoded names', c == 200 and b == b'with space\n')
c, h, b = ask('HEAD /a.txt'); check('HEAD', c == 200 and b == b'' and h['content-length'] == '11')
c, h, b = ask('GET /'); check('the listing', c == 200 and b'a.txt' in b and b'sub%20dir/' in b and h['content-type'].startswith('text/html'))
check('names are safe in the page', b'<odd>' not in b and b'&lt;odd&gt;&amp;.txt' in b and b'%3Codd%3E%26.txt' in b)
c, h, b = ask('GET /page'); check('a folder without a slash', c == 301 and h['location'] == '/page/')
c, h, b = ask('GET /page/'); check('index.html', c == 200 and b == b'<h1>home</h1>')
c, h, b = ask('GET /nothing'); check('not there', c == 404)
for p in ['/../secret.txt', '/%2e%2e/secret.txt', '/sub%20dir/..%2f..%2fsecret.txt', '/..']:
    c, h, b = ask('GET ' + p); check('no way up: ' + p, c in (403, 404) and b'SECRET' not in b)
c, h, b = ask('GET /out-link'); check('a link that leaves the folder', c == 403 and b'SECRET' not in b)
c, h, b = ask('GET /in-link'); check('a link inside', c == 200 and b == b'hello file\n')
c, h, b = ask('GET /pipe'); check('a pipe is not a file', c == 403)
c, h, b = ask('GET /a.txt%00.png'); check('a zero byte', c == 400)
c, h, b = ask('POST /a.txt'); check('only GET and HEAD', c == 405 and h['allow'] == 'GET, HEAD')
c, h, b = ask('', b'nonsense\r\n\r\n'); check('nonsense', c == 400)
c, h, b = ask('GET /a.txt'); check('still serving', c == 200)
idle.close()
PY
grep -q 'GET /a.txt 200' "$T/log" || { echo "airn test (serve): the log"; cat "$T/log"; exit 1; }
# only this machine unless --lan
grep -q 'only this device' "$T/log" || { echo "airn test (serve): it must say that only this device reaches it"; cat "$T/log"; exit 1; }
kill $SERVEPID; wait $SERVEPID 2>/dev/null || true
"$M" serve "$T/www" -p 0 --lan > "$T/log2" 2>&1 &
SERVEPID=$!
i=0; while ! grep -q 'http://' "$T/log2" 2>/dev/null; do i=$((i+1)); [ $i -lt 100 ] || { echo "airn test (serve): --lan gave no address"; exit 1; }; sleep 0.05; done
grep -q 'other devices' "$T/log2" || { echo "airn test (serve): --lan must warn"; cat "$T/log2"; exit 1; }
kill $SERVEPID 2>/dev/null || true; wait $SERVEPID 2>/dev/null || true
# the words in any way: a file, a number alone, an address, a folder and a port
"$M" "$T/www/a.txt" 127.0.0.1 0 > "$T/log3" 2>&1 &
SERVEPID=$!
i=0; while ! grep -q 'http://' "$T/log3" 2>/dev/null; do i=$((i+1)); [ $i -lt 100 ] || { echo "airn test (serve): the form  airn FILE HOST PORT  gave no address"; cat "$T/log3"; exit 1; }; sleep 0.05; done
grep -q 'http://localhost:[0-9]*/a.txt' "$T/log3" || { echo "airn test (serve): the address of the file"; cat "$T/log3"; exit 1; }
P3=$(sed -n 's|.*http://localhost:\([0-9]*\)/a.txt|\1|p' "$T/log3" | head -1)
[ "$(python3 -I -c "import urllib.request,sys; print(urllib.request.urlopen('http://127.0.0.1:%s/a.txt' % sys.argv[1]).read().decode(), end='')" "$P3")" = "hello file" ] || { echo "airn test (serve): the file is not served"; exit 1; }
kill $SERVEPID; wait $SERVEPID 2>/dev/null || true
(cd "$T/www" && "$M" serve 0 > "$T/log4" 2>&1 & echo $! > "$T/pid4")
i=0; while ! grep -q 'http://' "$T/log4" 2>/dev/null; do i=$((i+1)); [ $i -lt 100 ] || { echo "airn test (serve): a number alone is the port"; exit 1; }; sleep 0.05; done
grep -q "serving .*www" "$T/log4" || { echo "airn test (serve): the folder is this one"; cat "$T/log4"; exit 1; }
kill "$(cat "$T/pid4")" 2>/dev/null || true
rc=0; "$M" serve 99999 >/dev/null 2>&1 || rc=$?; [ $rc = 2 ] || { echo "airn test (serve): a port too large must fail with 2 ($rc)"; exit 1; }
rc=0; "$M" serve nothing-like-it >/dev/null 2>&1 || rc=$?; [ $rc = 1 ] || { echo "airn test (serve): a word that is nothing must fail with 1 ($rc)"; exit 1; }
rc=0; "$M" serve -x >/dev/null 2>&1 || rc=$?; [ $rc = 2 ] || { echo "airn test (serve): a wrong option must fail with 2 ($rc)"; exit 1; }
# ---- download hands over to jurl, the words go as they are
mkdir -p "$T/bin"
printf '#!/bin/sh\necho "jurl $*"\n' > "$T/bin/jurl"; chmod +x "$T/bin/jurl"
out=$(PATH="$T/bin:$PATH" "$M" download https://x.y/f.zip -o f.zip 2>&1) || fail "hand over: download"; [ "$out" = "jurl https://x.y/f.zip -o f.zip" ] || fail "download: $out"
rc=0; out=$(PATH="/nonexistent:/system/bin" "$M" download x 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q "cnf install jurl" || fail "a tool that is not there says how to get it: $out"
rc=0; out=$("$M" download 2>&1) || rc=$?; [ $rc = 2 ] || fail "download without an address ($rc)"
# ---- the log: what airn asked, one line of JSON for each request; off unless --log FILE (or AIRN_LOG) says so
L="$T/log.jsonl"
rm -f "$L"; "$M" get "$U/ok" > /dev/null || fail "get without a log"; [ ! -e "$L" ] || fail "no log unless it is asked for"
"$M" get "$U/ok" --log "$L" > /dev/null || fail "get --log"
[ "$(wc -l < "$L")" = 1 ] || fail "one line for one request: $(cat "$L")"
grep -q '"kind":"http"' "$L" && grep -q '"method":"GET"' "$L" && grep -q '"status":200' "$L" && grep -q "\"url\":\"$U/ok\"" "$L" && grep -q '"bytes":7' "$L" && grep -q '"ms":' "$L" && grep -q '"t":"20' "$L" || fail "the line of the log: $(cat "$L")"
"$M" get "$U/redir" --log "$L" > /dev/null; n=$(wc -l < "$L"); [ "$n" = 3 ] || fail "a redirect is two requests ($n lines)"
"$M" post "$U/echo" 'a=1' --log "$L" > /dev/null; tail -1 "$L" | grep -q '"method":"POST"' || fail "a post in the log"
out=$("$M" get "http://127.0.0.1:1/" --log "$L" 2>&1) || true; tail -1 "$L" | grep -q '"status":0' && tail -1 "$L" | grep -q '"error":"[^"]' || fail "a failed request has its error: $(tail -1 "$L")"
out=$(AIRN_LOG="$L" "$M" log -n 3) || fail "airn log"; [ "$(echo "$out" | wc -l)" = 3 ] || fail "three lines: $out"
echo "$out" | grep -q "GET" && echo "$out" | grep -q "$U" || fail "the lines are readable: $out"
out=$(AIRN_LOG="$L" "$M" get "$U/ok") && [ "$(wc -l < "$L")" -ge 1 ] || fail "AIRN_LOG turns the log on"
AIRN_LOG="$L" "$M" log clear > /dev/null; [ ! -s "$L" ] || fail "log clear"
rc=0; out=$("$M" get "$U/ok" --log 2>&1) || rc=$?; [ $rc = 2 ] || fail "--log needs a file ($rc)"
# a url with a quote and a backslash is written as JSON
"$M" get "$U/missing?x=%22a%22" --log "$L" > /dev/null 2>&1 || true; python3 -I -c "import json,sys; [json.loads(l) for l in open(sys.argv[1])]" "$L" || fail "every line is JSON"
echo "airn tests: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
