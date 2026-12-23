#!/bin/sh
# tests/readme_example.sh BINDIR: the example of the cover of README.md, run with the built tools of BINDIR; the expected words are the ones the cover shows
set -eu
B=$(cd "$1" && pwd)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"
"$B/dd" if=/dev/zero of=z.bin bs=1k count=4 2> err.txt
[ "$(wc -c < z.bin | tr -d ' ')" = 4096 ] || { echo "readme example: z.bin is not 4096 bytes"; exit 1; }
[ "$(sed -n 1p err.txt)" = "4+0 records in" ] || { echo "readme example: the first report line"; exit 1; }
echo hello > a.txt; echo world > b.txt
"$B/ar" rc lib.a a.txt b.txt
[ "$("$B/ar" p lib.a b.txt)" = world ] || { echo "readme example: ar p"; exit 1; }
echo "readme example: ok"
