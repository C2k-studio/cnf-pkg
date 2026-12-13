#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
T="$PWD/_out/top"
[ "$("$T" --version)" = "top $(cat VERSION)" ] || { echo "top test: --version differs from VERSION"; exit 1; }
"$T" --help >/dev/null || { echo "top test: --help"; exit 1; }
out=$("$T" -n 1)
echo "$out" | grep -q "PID  *USER  *PR  *NI  *VIRT  *RES  *SHR  *S  *%CPU  *%MEM  *TIME+  *ARGS" || { echo "top test: no header: $out"; exit 1; }
echo "$out" | grep -q "^ *$$ " || { echo "top test: this shell ($$) is not in the list"; exit 1; }
rc=0; "$T" --nothing >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "top test: a wrong option must fail with 2"; exit 1; }
# live: the screen of its own is entered and left again, q leaves (needs jpty next door)
if [ -x ../jpty/_out/jpty ]; then
  OUT=$( ( sleep 1.5; printf 'q'; sleep 0.5 ) | timeout 20 ../jpty/_out/jpty -w 60 -h 15 "$T" 2>&1 | od -An -c | tr -d ' \n' || true)
  echo "$OUT" | grep -q '033\[?1049h' || { echo "top test: no screen of its own"; exit 1; }
  echo "$OUT" | grep -q '033\[?1049l' || { echo "top test: the old screen did not come back"; exit 1; }
fi
# keys: find a program by a part of its name, choose it with the arrows, end it with k and y (the process is gone afterwards)
if [ -x ../jpty/_out/jpty ]; then
  V=$(mktemp -d); trap 'kill $VP 2>/dev/null || true; rm -rf "$V"' EXIT
  cp "$(command -v sleep)" "$V/topvictim"; "$V/topvictim" 300 & VP=$!
  sleep 0.3
  FR=$( ( sleep 1.2; printf '/topvic'; sleep 0.4; printf '\r'; sleep 0.5; printf '\033[B'; sleep 0.4; printf '\033[A'; sleep 0.4; printf 'k'; sleep 0.5; printf 'n'; sleep 0.5; printf 'k'; sleep 0.4; printf 'y'; sleep 1.2; printf 'q'; sleep 0.5 ) | timeout 30 ../jpty/_out/jpty -w 70 -h 15 "$T" 2>&1 | od -An -c | tr -d ' \n' || true)
  echo "$FR" | grep -q 'find:topvic' || { echo "top test: the find line"; exit 1; }
  echo "$FR" | grep -q 'topvictim' || { echo "top test: the program found by a part of its name"; exit 1; }
  echo "$FR" | grep -q '?y/n' || { echo "top test: k asks first"; exit 1; }
  echo "$FR" | grep -q 'nothingended' || { echo "top test: n ends nothing"; exit 1; }
  sleep 0.3
  if kill -0 $VP 2>/dev/null; then echo "top test: k then y must end the program"; exit 1; fi
fi
echo "top test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
