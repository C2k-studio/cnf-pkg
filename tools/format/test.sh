#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null 2>&1
P="$PWD/_out/fmtj"
[ "$("$P" --version)" = "fmtj $(cat VERSION)" ] || { echo "fmtj test: --version differs from VERSION"; exit 1; }
"$P" --help | grep -q "^USAGE" || { echo "fmtj test: --help has no USAGE"; exit 1; }
"$P" --words | grep -q "^flag" || { echo "fmtj test: --words"; exit 1; }
command -v jexcmp >/dev/null 2>&1 || [ -n "${JCMP:-}" ] || { echo "fmtj test: ok (no compiler for the rest)"; exit 0; }
D=$(mktemp -d); printf 'i64 main() {   \n\n\n\n    return 0;\t\n}\n' > "$D/a.jex"
( cd "$D"
  rc=0; "$P" -c a.jex >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "fmtj test: -c must say 1 for a file that would change (got $rc)"; exit 1; }
  "$P" >/dev/null 2>&1; "$P" -c || { echo "fmtj test: a formatted file must stay formatted"; exit 1; } )
rm -rf "$D"
echo "fmtj test: ok"
