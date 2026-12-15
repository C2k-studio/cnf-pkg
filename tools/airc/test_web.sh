#!/bin/sh
# airc: a small server of python (server.py) answers; a pretend cmf (fake_app.py) takes the window
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
M="$PWD/_out/airc"; F="$PWD/fake_app.py"
[ "$("$M" --version)" = "airc $(cat VERSION)" ] || { echo "airc test: --version differs from VERSION"; exit 1; }
"$M" --help >/dev/null || { echo "airc test: --help"; exit 1; }
T=$(mktemp -d); trap 'kill $SPID $SERVEPID 2>/dev/null || true; rm -rf "$T"' EXIT
SPID=; SERVEPID=
python3 -I server.py > "$T/port" &
SPID=$!
i=0; while [ ! -s "$T/port" ]; do i=$((i+1)); [ $i -lt 100 ] || { echo "airc test: no server"; exit 1; }; sleep 0.05; done
U="http://127.0.0.1:$(cat "$T/port")"
fail() { echo "airc test: $1"; echo "$out"; exit 1; }
has() { echo "$out" | grep -qF -- "$1" || fail "wanted: $1"; }
hasnt() { echo "$out" | grep -qF -- "$1" && fail "not wanted: $1" || true; }
# ---- inspect
out=$("$M" inspect "$U/") || fail "inspect"
has "200"; has "title: Mipo Test"; has "links: 3 on this site, 1 elsewhere"; has "forms: 1"; has "scripts: 1"; has "Server: TestSrv/1.2.3"
out=$("$M" inspect "$U/redir") || fail "inspect a redirect"; has "-> 302"; has "$U/ok"
# ---- site
out=$("$M" site "$U/") || fail "site"
has "warn  no Content-Security-Policy"; has "warn  no X-Content-Type-Options"; has "warn  no X-Frame-Options"; has "warn  no Referrer-Policy"
has "warn  the Server header tells the version: TestSrv/1.2.3"; has "warn  X-Powered-By tells what runs the site: Py"
has "warn  cookie sid has no HttpOnly"; has "warn  cookie sid has no SameSite"
has "warn  Access-Control-Allow-Origin is * together with credentials"
has "warn  broken link: /missing (404)"; hasnt "broken link: /ok"; hasnt "broken link: /redir"; hasnt "other.example"
has "info  robots.txt is there"; has "info  /.well-known/security.txt is not there"
has "warnings: "
n=$(echo "$out" | grep -c '^warn'); [ "$n" -ge 9 ] || fail "the number of warnings: $n"
rc=0; "$M" site --strict "$U/" >/dev/null || rc=$?; [ $rc = 1 ] || fail "--strict with warnings gives 1"
out=$("$M" site "$U/good") || fail "site good"
hasnt "warn  "; has "ok    Content-Security-Policy"; has "ok    the page cannot be framed"; has "warnings: 0"
"$M" site --strict "$U/good" >/dev/null || fail "--strict without warnings gives 0"
rc=0; out=$("$M" site "javascript:1" 2>&1) || rc=$?; [ $rc = 2 ] || fail "site takes only http and https"
# ---- the other tools of the net: airc hands over and the words go as they are
mkdir -p "$T/bin"
for tool in dig nc ifconfig route ssh scp; do printf '#!/bin/sh\necho "%s $*"\n' "$tool" > "$T/bin/$tool"; chmod +x "$T/bin/$tool"; done
hand() { out=$(PATH="$T/bin:$PATH" "$M" "$@" 2>&1) || fail "hand over: $*"; }
hand dns example.org MX; [ "$out" = "dig example.org MX" ] || fail "dns: $out"
hand tcp host 80; [ "$out" = "nc host 80" ] || fail "tcp: $out"
hand ip; [ "$out" = "ifconfig " ] || fail "ip alone: $out"
hand ip -a; [ "$out" = "ifconfig -a" ] || fail "ip with a word: $out"
hand route; [ "$out" = "route " ] || fail "route: $out"
hand ssh me@host -p 22; [ "$out" = "ssh me@host -p 22" ] || fail "ssh: $out"
hand scp a.txt me@host:; [ "$out" = "scp a.txt me@host:" ] || fail "scp: $out"
echo "airc web tests: ok"
