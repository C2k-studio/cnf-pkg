#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
U="$PWD/_out/unzip"
[ "$("$U" --version)" = "unzip $(cat VERSION) (forwards to zipj)" ] || { echo "unzip test: --version"; exit 1; }
"$U" --help > /dev/null || { echo "unzip test: --help"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"; printf '#!/bin/sh\necho "unj got: $*" > "%s/called.txt"\n' "$T" > "$T/bin/unj"; chmod +x "$T/bin/unj"
PATH="$T/bin:$PATH" "$U" -d dest a.zip > /dev/null
[ "$(cat "$T/called.txt")" = "unj got: -o dest a.zip" ] || { echo "unzip test: -d becomes -o: $(cat "$T/called.txt")"; exit 1; }
PATH="$T/bin:$PATH" "$U" -l a.zip > /dev/null
[ "$(cat "$T/called.txt")" = "unj got: -l a.zip" ] || { echo "unzip test: -l"; exit 1; }
# --words: the words of the tool (docs/CLI-STANDARD.md section 11): the first line names the tool and its version, and there is a line for the tool
"$U" --words | head -1 | grep -q "^# unzip $(cat VERSION)$" || { echo "unzip test: --words: the first line"; exit 1; }
"$U" --words | grep -q "^cmd   " || { echo "unzip test: --words: no cmd line"; exit 1; }
echo "unzip test: ok"
