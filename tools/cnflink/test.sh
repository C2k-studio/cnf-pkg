#!/bin/sh
# cnflink: a pretend app answers; apps prints the list, errors give a failure, no app gives a failure, notify sends its message
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
[ "$(./_out/cnflink --version)" = "cnflink $(cat VERSION)" ] || { echo "cnflink test: --version"; exit 1; }
./_out/cnflink --words | head -1 | grep -q "^# cnflink $(cat VERSION)$" || { echo "cnflink test: --words: the first line is not # cnflink VERSION"; exit 1; }
J="$PWD/_out/cnflink"; F="$PWD/fake_app.py"
out=$(python3 -I "$F" "$J" ok -aps 2>&1) || { echo "cnflink test: apps: $out"; exit 1; }
echo "$out" | grep -q "com.jaric.app" || { echo "cnflink test: apps list: $out"; exit 1; }
out=$(python3 -I "$F" "$J" ok -viw https://example.org/a 2>&1) || { echo "cnflink test: view: $out"; exit 1; }
echo "$out" | grep -q "intent;view;https://example.org/a" || { echo "cnflink test: view message: $out"; exit 1; }
out=$(python3 -I "$F" "$J" ok -snd hello world 2>&1) || { echo "cnflink test: send: $out"; exit 1; }
echo "$out" | grep -q "intent;send;hello world" || { echo "cnflink test: send message: $out"; exit 1; }
if python3 -I "$F" "$J" error -ap nothing > /dev/null 2>&1; then echo "cnflink test: an error must fail"; exit 1; fi
out=$(python3 -I "$F" "$J" ok -ntf Title some text 2>&1) || { echo "cnflink test: notify: $out"; exit 1; }
echo "$out" | grep -q "notify;Title;some text" || { echo "cnflink test: notify message: $out"; exit 1; }
# a file next to the person: the app gets the real path; a missing file fails; -viw FILE opens it
TD=$(mktemp -d); echo hi > "$TD/Blonde.mp3"
out=$(cd "$TD" && python3 -I "$F" "$J" ok -sh Blonde.mp3 2>&1) || { echo "cnflink test: share a file here: $out"; rm -rf "$TD"; exit 1; }
echo "$out" | grep -q "intent;share;.*/Blonde.mp3" || { echo "cnflink test: share path: $out"; rm -rf "$TD"; exit 1; }
if (cd "$TD" && python3 -I "$F" "$J" ok -sh nothing.mp3 > /dev/null 2>&1); then echo "cnflink test: a missing file must fail"; rm -rf "$TD"; exit 1; fi
out=$(cd "$TD" && python3 -I "$F" "$J" ok -viw Blonde.mp3 2>&1) || true
echo "$out" | grep -q "open;.*/Blonde.mp3" || { echo "cnflink test: view a file: $out"; rm -rf "$TD"; exit 1; }
rm -rf "$TD"
# docs/CLI-STANDARD.md: a page for each command (the old flag gives the same page), a wrong command is marked with the word that was meant (exit 2)
T9=$(mktemp -d)
for c in view send share install pick call app apps notify; do
    "$J" help $c > "$T9/h1.txt" 2>&1 || { echo "cnflink test: help $c does not exit 0"; rm -rf "$T9"; exit 1; }
    "$J" $c --help > "$T9/h2.txt" 2>&1 || { echo "cnflink test: $c --help does not exit 0"; rm -rf "$T9"; exit 1; }
    cmp -s "$T9/h1.txt" "$T9/h2.txt" || { echo "cnflink test: help $c differs from $c --help"; rm -rf "$T9"; exit 1; }
    grep -q "^USAGE" "$T9/h1.txt" || { echo "cnflink test: the page of $c has no USAGE"; rm -rf "$T9"; exit 1; }
done
"$J" -viw --help | grep -q "^USAGE   cnflink view" || { echo "cnflink test: -viw --help"; rm -rf "$T9"; exit 1; }
rc=0; got=$("$J" vew 2>&1) || rc=$?
[ "$rc" = 2 ] || { echo "cnflink test: a wrong command must exit 2"; rm -rf "$T9"; exit 1; }
case "$got" in *'unknown command "vew"'*'^^^'*'did you mean:  cnflink view'*) ;; *) echo "cnflink test: the message of a wrong command: $got"; rm -rf "$T9"; exit 1 ;; esac
rc=0; "$J" help nosuch >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || { echo "cnflink test: help of a page that does not exist must exit 2"; rm -rf "$T9"; exit 1; }
rm -rf "$T9"
echo "cnflink test: ok"
