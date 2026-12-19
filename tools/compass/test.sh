#!/bin/sh
# compass: --version, --help, --words, a wrong word, the way once (a pretend app answers 47 degrees), and the radar on a pty (frames drawn over each other, N and the degrees, q leaves)
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
P="$PWD/_out/compass"
[ "$("$P" --version)" = "compass $(cat VERSION)" ] || { echo "compass test: --version differs from VERSION"; exit 1; }
"$P" --help | grep -q "^USAGE" || { echo "compass test: --help has no USAGE"; exit 1; }
"$P" --words | grep -q "^flag" || { echo "compass test: --words"; exit 1; }
rc=0; "$P" zzz >/dev/null 2>&1 || rc=$?; [ $rc -eq 2 ] || { echo "compass test: a wrong word must give 2"; exit 1; }
rc=0; "$P" --once 2>&1 | grep -q "needs the app" || { echo "compass test: without the app it must say so"; exit 1; }
S="${TMPDIR:-/tmp}/compass_fake.sock"
FAKE_SOCK="$S" python3 -I fake_app.py &
FP=$!
sleep 1
out=$(CMF_API="$S" "$P" --once) || { kill $FP; echo "compass test: --once"; exit 1; }
[ "$out" = "NE 47" ] || { kill $FP; echo "compass test: --once said '$out'"; exit 1; }
python3 test_pty.py "$P" "$S" || { kill $FP; exit 1; }
kill $FP 2>/dev/null || true
python3 test_hangup.py "$P" || { echo "compass test: a dead session must end the program"; exit 1; }
echo "compass test: ok"
