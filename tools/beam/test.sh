#!/bin/sh
# beam test on the loopback: a binary file (every byte value, 300 KB) goes through `beam send` and `beam get`; a wrong code is refused and the sender goes on waiting.
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
B="$PWD/_out/beam"
[ "$("$B" --version)" = "beam $(cat VERSION)" ] || { echo "beam test: --version"; exit 1; }
"$B" --help > /dev/null || { echo "beam test: --help"; exit 1; }
[ "$("$B" --help | awk 'length > 38' | wc -l | tr -d ' ')" = 0 ] || { echo "beam test: a help line is longer than 38 columns"; exit 1; }
"$B" --words | head -1 | grep -q "^# beam $(cat VERSION)$" || { echo "beam test: --words: the first line"; exit 1; }
for bad in "nope" "send" "get" "send -x f" "get -x c" "send -p 0 f" "get nocode"; do
  rc=0; "$B" $bad >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "beam test: [$bad] must exit 2, got $rc"; exit 1; }
done
T=$(mktemp -d); trap 'kill $SP 2>/dev/null || true; rm -rf "$T"' EXIT
python3 -c "
import sys
b = bytes(range(256)) * 1200
open('$T/blob.bin', 'wb').write(b)"
mkdir "$T/in"
"$B" send -t 30 "$T/blob.bin" > "$T/send.out" 2> "$T/send.err" &
SP=$!
i=0; while ! grep -q "beam get" "$T/send.out" 2>/dev/null && [ $i -lt 100 ]; do sleep 0.1; i=$((i+1)); done
CODE=$(awk '/beam get/{print $3}' "$T/send.out")
[ -n "$CODE" ] || { echo "beam test: no code printed: $(cat "$T/send.out" "$T/send.err")"; exit 1; }
PORTPART=${CODE#*:}
LOCAL="127.0.0.1:$PORTPART"
rc=0; "$B" get -d "$T/in" "127.0.0.1:${PORTPART%%/*}/wrongtok" > /dev/null 2> "$T/wrong.err" || rc=$?
[ "$rc" = 1 ] || { echo "beam test: a wrong code must exit 1, got $rc"; exit 1; }
grep -q "refused" "$T/wrong.err" || { echo "beam test: the message of a wrong code: $(cat "$T/wrong.err")"; exit 1; }
"$B" get -d "$T/in" "$LOCAL" > "$T/get.out" || { echo "beam test: get failed: $(cat "$T/get.out")"; exit 1; }
wait $SP || { echo "beam test: the sender did not end well: $(cat "$T/send.err")"; exit 1; }
cmp "$T/blob.bin" "$T/in/blob.bin" || { echo "beam test: the file differs"; exit 1; }
grep -q "got .*blob.bin (307200 bytes)" "$T/get.out" || { echo "beam test: the message of get: $(cat "$T/get.out")"; exit 1; }
grep -q "^beam: sent$" "$T/send.out" || { echo "beam test: the sender must say sent: $(cat "$T/send.out")"; exit 1; }
# a file that is there is not replaced without -f
"$B" send -t 20 "$T/blob.bin" > "$T/send2.out" 2>&1 &
SP=$!
i=0; while ! grep -q "beam get" "$T/send2.out" 2>/dev/null && [ $i -lt 100 ]; do sleep 0.1; i=$((i+1)); done
CODE2=$(awk '/beam get/{print $3}' "$T/send2.out"); P2=${CODE2#*:}
rc=0; "$B" get -d "$T/in" "127.0.0.1:$P2" > /dev/null 2> "$T/there.err" || rc=$?
[ "$rc" = 1 ] && grep -q "is there already" "$T/there.err" || { echo "beam test: an existing file must be kept: rc $rc $(cat "$T/there.err")"; exit 1; }
kill $SP 2>/dev/null || true
echo "beam test: ok"
