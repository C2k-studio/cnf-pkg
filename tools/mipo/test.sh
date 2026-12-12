#!/bin/sh
# mipo: a small server of python (server.py) answers; a pretend exshell (fake_app.py) takes the window
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
CLI_DIR="$PWD"
M="$PWD/_out/mipo"; F="$PWD/fake_app.py"
[ "$("$M" --version)" = "mipo $(cat VERSION)" ] || { echo "mipo test: --version differs from VERSION"; exit 1; }
"$M" --help >/dev/null || { echo "mipo test: --help"; exit 1; }
T=$(mktemp -d); trap 'kill $SPID $SERVEPID 2>/dev/null || true; rm -rf "$T"' EXIT
SPID=; SERVEPID=
python3 -I server.py > "$T/port" &
SPID=$!
i=0; while [ ! -s "$T/port" ]; do i=$((i+1)); [ $i -lt 100 ] || { echo "mipo test: no server"; exit 1; }; sleep 0.05; done
U="http://127.0.0.1:$(cat "$T/port")"
fail() { echo "mipo test: $1"; echo "$out"; exit 1; }
has() { echo "$out" | grep -qF -- "$1" || fail "wanted: $1"; }
hasnt() { echo "$out" | grep -qF -- "$1" && fail "not wanted: $1" || true; }
L="$T/log.jsonl"
# ---- the words that moved: mipo says where they went
for w in get post serve download; do rc=0; out=$("$M" $w x 2>&1) || rc=$?; [ $rc = 2 ] && echo "$out" | grep -q "airn $w" || fail "$w moved to airn: $out"; done
for w in inspect scan dns ports tcp ip route ssh scp; do rc=0; out=$("$M" $w x 2>&1) || rc=$?; [ $rc = 2 ] && echo "$out" | grep -q "airc $w" || fail "$w moved to airc: $out"; done
# ---- open (the window of exshell)
rc=0; out=$(env -u EXSHELL "$M" open localhost:8000 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q exshell || fail "open outside exshell"
out=$(python3 -I "$F" "$M" "$T" q open localhost:8000) || fail "open, q"
has "open;localhost:8000"; has "close"; has "loaded localhost:8000  (My page)"; has "log: hello from the page  (app.js:3)"
echo "$out" | grep -q "ESC" && fail "an escape letter of the page reached the terminal" || true
out=$(python3 -I "$F" "$M" "$T" keys open localhost:1) || fail "keys"
got=$(echo "$out" | grep -v '^TEXT' | tr '\n' ' '); [ "$got" = "open;localhost:1 reload back forward stop close " ] || fail "r b f s q: $got"
out=$(python3 -I "$F" "$M" "$T" none forget) || fail "forget"
has "clear"; has "forgotten"
# mipo open FILE: the file is served on this device for as long as the window is open, and its address is opened
printf '<h1>quiz</h1>' > "$T/quiz.html"
out=$(cd "$T" && python3 -I "$F" "$M" "$T" fetch open quiz.html) || fail "open a file"
has "fetched <h1>quiz</h1>"; has "open;http://localhost:"; has "/quiz.html"; has "close"
# the program is told that the address is refused: it ends at once and does not send  close  (the app would answer into the shell)
rc=0; out=$(python3 -I "$F" "$M" "$T" refuse open "javascript:1") || rc=$?; [ $rc = 1 ] || fail "a refused address ends with 1 ($rc)"
has "not an address that the web window takes"; hasnt "close"
# the page's own requests, with -v and --log (the window of the app tells them after  web;watch;on)
out=$(python3 -I "$F" "$M" "$T" q open localhost:1 -v) || fail "open -v"
has "request: GET http://localhost:1/app.js"; has "watch;on"; has "request: GET http://cdn.example/x.png?a=1;b=2"
out=$(python3 -I "$F" "$M" "$T" q open localhost:1) || fail "open without -v"
hasnt "request:"; hasnt "watch"
rm -f "$L"; out=$(python3 -I "$F" "$M" "$T" q open localhost:1 --log "$L") || fail "open --log"
grep -q '"kind":"page"' "$L" && grep -q 'cdn.example/x.png' "$L" && grep -q '"kind":"console"' "$L" || fail "the page and its console are in the log: $(cat "$L")"
echo "mipo tests: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
