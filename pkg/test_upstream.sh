#!/bin/sh
# test_upstream.sh: upstream-check.py without the net: a folder of recipes and pages on the disk (file:// addresses)
set -eu
cd "$(dirname "$0")"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/recipes"
printf '<a href="foo-1.2.tar.gz">x</a> <a href="foo-1.10.tar.gz">x</a> <a href="foo-1.9.tar.gz">x</a>\n' > "$T/page_foo.html"
printf '<a href="bar-2.0.tar.gz">x</a>\n' > "$T/page_bar.html"
printf '# foo\n# upstream: html-link file://%s/page_foo.html foo-([0-9.]+)\\.tar\\.gz\nNAME=foo; VER=1.2\n. lib.sh\n' "$T" > "$T/recipes/foo.sh"
printf '# bar\n# upstream: html-link file://%s/page_bar.html bar-([0-9.]+)\\.tar\\.gz\nNAME=bar; VER=2.0\n' "$T" > "$T/recipes/bar.sh"
printf '# baz has no upstream line\nNAME=baz; VER=0.1\n' > "$T/recipes/baz.sh"
printf '# qux\n# upstream: html-link file://%s/nothing.html q-([0-9.]+)\n NAME=qux; VER=1\n' "$T" > "$T/recipes/qux.sh"
rc=0; out=$(RECIPES_DIR="$T/recipes" python3 upstream-check.py 2>&1) || rc=$?
echo "$out" | grep -q "^foo .*1.2 -> 1.10  NEWER" || { echo "upstream test: 1.10 must be newer than 1.2 (a number, not text): $out"; exit 1; }
echo "$out" | grep -q "^bar .*2.0  up to date" || { echo "upstream test: bar: $out"; exit 1; }
echo "$out" | grep -q "^baz .*no-upstream-line" || { echo "upstream test: baz: $out"; exit 1; }
[ "$rc" = 2 ] || { echo "upstream test: a check that fails must exit 2 (got $rc)"; exit 1; }
RECIPES_DIR="$T/recipes" python3 upstream-check.py foo --bump >/dev/null 2>&1 || true
grep -q "VER=1.10" "$T/recipes/foo.sh" || { echo "upstream test: --bump did not write the new VER"; exit 1; }
RECIPES_DIR="$T/recipes" python3 upstream-check.py foo bar --json | python3 -c "import json,sys; d=json.load(sys.stdin); assert [x['status'] for x in d] == ['same','same'], d" || { echo "upstream test: --json after the bump"; exit 1; }
echo "upstream test: ok"
