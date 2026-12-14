#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
W="$PWD/_out/wget"
[ "$("$W" --version)" = "wget 0.1.1 (forwards to cgate)" ] || { echo "wget test: --version"; exit 1; }
"$W" --help > /dev/null || { echo "wget test: --help"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"; printf '#!/bin/sh\necho "cgate got: $*" > "%s/called.txt"\n' "$T" > "$T/bin/cgate"; chmod +x "$T/bin/cgate"
PATH="$T/bin:$PATH" "$W" -O out.txt https://example.com/a.txt > /dev/null
[ "$(cat "$T/called.txt")" = "cgate got: -o out.txt https://example.com/a.txt" ] || { echo "wget test: -O becomes cgate's lowercase -o: $(cat "$T/called.txt")"; exit 1; }
PATH="$T/bin:$PATH" "$W" -q https://example.com/a.txt > /dev/null
[ "$(cat "$T/called.txt")" = "cgate got: -q https://example.com/a.txt" ] || { echo "wget test: -q: $(cat "$T/called.txt")"; exit 1; }
PATH="$T/bin:$PATH" "$W" -P dl https://example.com/a.txt > /dev/null
[ "$(cat "$T/called.txt")" = "cgate got: -P dl https://example.com/a.txt" ] || { echo "wget test: -P: $(cat "$T/called.txt")"; exit 1; }
rc=0; PATH="/system/bin" "$W" https://example.com/a.txt 2>&1 | grep -q "cgate is not here" || rc=1; [ "$rc" = 0 ] || { echo "wget test: a clear message when cgate is missing"; exit 1; }
echo "wget test: ok"
