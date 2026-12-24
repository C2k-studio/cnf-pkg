#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
T2="$PWD/_out/tar"
[ "$("$T2" --version)" = "tar $(cat VERSION) (forwards to tarj)" ] || { echo "tar test: --version"; exit 1; }
"$T2" --help > /dev/null || { echo "tar test: --help"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"; printf '#!/bin/sh\necho "tarj got: $*" > "%s/called.txt"\n' "$T" > "$T/bin/tarj"; chmod +x "$T/bin/tarj"
PATH="$T/bin:$PATH" "$T2" -xf a.tar -C dest > /dev/null
[ "$(cat "$T/called.txt")" = "tarj got: x a.tar -o dest" ] || { echo "tar test: -xf -C: $(cat "$T/called.txt")"; exit 1; }
PATH="$T/bin:$PATH" "$T2" -tf a.tar > /dev/null
[ "$(cat "$T/called.txt")" = "tarj got: t a.tar" ] || { echo "tar test: -tf"; exit 1; }
PATH="$T/bin:$PATH" "$T2" -czf out.tar.gz f1 f2 > /dev/null
[ "$(cat "$T/called.txt")" = "tarj got: c out.tar.gz f1 f2" ] || { echo "tar test: -czf: $(cat "$T/called.txt")"; exit 1; }
# --words: the words of the tool (docs/CLI-STANDARD.md section 11): the first line names the tool and its version, and there is a line for the tool
"$T2" --words | head -1 | grep -q "^# tar $(cat VERSION)$" || { echo "tar test: --words: the first line"; exit 1; }
"$T2" --words | grep -q "^cmd   " || { echo "tar test: --words: no cmd line"; exit 1; }
echo "tar test: ok"
