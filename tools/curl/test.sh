#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
C="$PWD/_out/curl"
[ "$("$C" --version)" = "curl $(cat VERSION) (forwards to cgate)" ] || { echo "curl test: --version"; exit 1; }
"$C" --help > /dev/null || { echo "curl test: --help"; exit 1; }
"$C" --words | head -1 | grep -q "^# curl $(cat VERSION)$" || { echo "curl test: --words: the first line"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"; printf '#!/bin/sh\necho "cgate got: $*" > "%s/called.txt"\n' "$T" > "$T/bin/cgate"; chmod +x "$T/bin/cgate"
run() { PATH="$T/bin:$PATH" "$C" "$@" > /dev/null; cat "$T/called.txt"; }
check() { want=$1; shift; got=$(run "$@"); [ "$got" = "cgate got: $want" ] || { echo "curl test: curl $*: got [$got] want [$want]"; exit 1; }; }
# the expected words are written by hand from the curl manual (what each option means) and the cgate help (what it is called there)
check "https://e.org/a -o -" https://e.org/a
check "-o out.txt https://e.org/a" -o out.txt https://e.org/a
check "-O https://e.org/a" -O https://e.org/a
check "-q -f https://e.org/a -o -" -s -S -L -f https://e.org/a
check "-I https://e.org/a" -I https://e.org/a
check "-X POST -H A: b -d x=1 https://e.org/a -o -" -X POST -H "A: b" -d x=1 https://e.org/a
check "-u me:pw -A ag -w %{http_code} https://e.org/a -o -" -u me:pw -A ag -w '%{http_code}' https://e.org/a
rc=0; "$C" -k https://e.org/a 2>/dev/null || rc=$?; [ "$rc" = 2 ] || { echo "curl test: -k must exit 2, got $rc"; exit 1; }
rc=0; "$C" --no-such-option 2>/dev/null || rc=$?; [ "$rc" = 2 ] || { echo "curl test: a wrong option must exit 2, got $rc"; exit 1; }
rc=0; "$C" -s 2>/dev/null || rc=$?; [ "$rc" = 2 ] || { echo "curl test: no URL must exit 2, got $rc"; exit 1; }
rc=0; PATH="/system/bin" "$C" https://e.org/a 2>&1 | grep -q "cgate is not here" || rc=1; [ "$rc" = 0 ] || { echo "curl test: a clear message when cgate is missing"; exit 1; }
echo "curl test: ok"
