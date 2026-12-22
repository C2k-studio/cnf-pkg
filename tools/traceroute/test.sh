#!/bin/sh
# traceroute test: the loopback answers "port unreachable" at once (the host itself), so the way to 127.0.0.1 is one line and exit 0; the words are checked too.
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
R="$PWD/_out/traceroute"
[ "$("$R" --version)" = "traceroute $(cat VERSION)" ] || { echo "traceroute test: --version"; exit 1; }
"$R" --help > /dev/null || { echo "traceroute test: --help"; exit 1; }
[ "$("$R" --help | awk 'length > 38' | wc -l | tr -d ' ')" = 0 ] || { echo "traceroute test: a help line is longer than 38 columns"; exit 1; }
"$R" --words | head -1 | grep -q "^# traceroute $(cat VERSION)$" || { echo "traceroute test: --words: the first line"; exit 1; }
for bad in "--nope x" "-m 0 x" "-q 99 x" "-w x y" "a b"; do
  rc=0; "$R" $bad >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "traceroute test: [$bad] must exit 2, got $rc"; exit 1; }
done
rc=0; "$R" -m 3 >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "traceroute test: no host must exit 2, got $rc"; exit 1; }
rc=0; "$R" no-such-host.invalid >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "traceroute test: an unknown name must exit 1, got $rc"; exit 1; }
out=$("$R" -m 3 -q 1 -w 1 127.0.0.1)
[ "$(printf '%s\n' "$out" | head -1)" = "traceroute to 127.0.0.1 (127.0.0.1), 3 hops max" ] || { echo "traceroute test: the first line: $out"; exit 1; }
printf '%s\n' "$out" | sed -n 2p | grep -Eq '^ 1  127\.0\.0\.1  [0-9]+ ms$' || { echo "traceroute test: the hop line: $out"; exit 1; }
[ "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" = 2 ] || { echo "traceroute test: it must stop at the host: $out"; exit 1; }
echo "traceroute test: ok"
