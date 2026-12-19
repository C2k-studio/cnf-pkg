#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null 2>&1
P="$PWD/_out/lint"
[ "$("$P" --version)" = "lint $(cat VERSION)" ] || { echo "lint test: --version differs from VERSION"; exit 1; }
"$P" --help | grep -q "^USAGE" || { echo "lint test: --help has no USAGE"; exit 1; }
"$P" --words | grep -q "^flag" || { echo "lint test: --words"; exit 1; }
rc=0; "$P" >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "lint test: no file must exit 2 (got $rc)"; exit 1; }
command -v jexcmp >/dev/null 2>&1 || [ -n "${JCMP:-}" ] || { echo "lint test: ok (no compiler for the rest)"; exit 0; }
D=$(mktemp -d); printf 'i64 main() {\n    i64 unused = 1;\n    return 0;\n}\n' > "$D/a.jex"
out=$("$P" "$D/a.jex"); echo "$out" | grep -q "0 errors, 1 warnings" || { echo "lint test: count: $out"; exit 1; }
rc=0; "$P" "$D/a.jex" --strict >/dev/null || rc=$?; [ "$rc" = 1 ] || { echo "lint test: --strict must fail on a warning"; exit 1; }
rm -rf "$D"
echo "lint test: ok"
