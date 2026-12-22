#!/bin/sh
# speed test on the loopback: what the client sent is what the server counted (TCP delivers every byte), both ways; the words are checked too.
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
S="$PWD/_out/speed"
[ "$("$S" --version)" = "speed $(cat VERSION)" ] || { echo "speed test: --version"; exit 1; }
"$S" --help > /dev/null || { echo "speed test: --help"; exit 1; }
[ "$("$S" --help | awk 'length > 38' | wc -l | tr -d ' ')" = 0 ] || { echo "speed test: a help line is longer than 38 columns"; exit 1; }
"$S" --words | head -1 | grep -q "^# speed $(cat VERSION)$" || { echo "speed test: --words: the first line"; exit 1; }
for bad in "nope" "test" "test -t 99 h" "test -t x h" "serve -p x" "serve -z" "test a b"; do
  rc=0; "$S" $bad >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "speed test: [$bad] must exit 2, got $rc"; exit 1; }
done
rc=0; "$S" test -t 1 127.0.0.1:1 >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "speed test: no server must exit 1, got $rc"; exit 1; }
T=$(mktemp -d); trap 'kill $SP 2>/dev/null || true; rm -rf "$T"' EXIT
for way in up down; do
  P=$((20000 + $$ % 20000)); [ "$way" = down ] && P=$((P + 1))
  "$S" serve -p $P -1 > "$T/serve.$way" 2>&1 &
  SP=$!
  i=0; while ! grep -q "waiting" "$T/serve.$way" 2>/dev/null && [ $i -lt 50 ]; do sleep 0.1; i=$((i+1)); done
  if [ $way = down ]; then "$S" test -r -t 1 127.0.0.1:$P > "$T/client.$way"; else "$S" test -t 1 127.0.0.1:$P > "$T/client.$way"; fi
  wait $SP
  cb=$(sed -n "s/^$way: \([0-9]*\) bytes in .*/\1/p" "$T/client.$way")
  sb=$(sed -n 's/^[a-z ]*: \([0-9]*\) bytes in .*/\1/p' "$T/serve.$way")
  [ -n "$cb" ] && [ "$cb" = "$sb" ] && [ "$cb" -gt 100000 ] || { echo "speed test ($way): the client counted [$cb], the server [$sb]: $(cat "$T/client.$way" "$T/serve.$way")"; exit 1; }
  grep -Eq "^$way: [0-9]+ bytes in [0-9]+\.[0-9][0-9] s \.\.\. [0-9]+\.[0-9][0-9] Mbit/s$" "$T/client.$way" || { echo "speed test ($way): the line: $(cat "$T/client.$way")"; exit 1; }
done
echo "speed test: ok"
