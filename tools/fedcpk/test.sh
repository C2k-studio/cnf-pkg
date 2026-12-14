#!/bin/sh
# test.sh [JCMP]: builds fedcpk and checks it without the net: a folder of recipes and pages on the disk (file:// addresses), the pages of help,
# the wrong command; `build` and `test` run on a fake recipe that makes a tiny package by hand (no compiler needed)
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh build.sh >/dev/null 2>&1 || { sh build.sh; echo "fedcpk test: it does not build"; exit 1; }
F="$PWD/_out/fedcpk"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
[ "$("$F" --version)" = "fedcpk $(cat VERSION)" ] || { echo "fedcpk test: --version differs from VERSION"; exit 1; }
for c in check build test new; do
    "$F" help $c | grep -q "^USAGE   fedcpk $c" || { echo "fedcpk test: the page of $c"; exit 1; }
    "$F" $c --help | grep -q "^USAGE   fedcpk $c" || { echo "fedcpk test: $c --help"; exit 1; }
done
"$F" --words | grep -q "^cmd   check" || { echo "fedcpk test: --words"; exit 1; }
rc=0; got=$("$F" chek 2>&1) || rc=$?
[ "$rc" = 2 ] || { echo "fedcpk test: a wrong command must exit 2 (got $rc)"; exit 1; }
# a repository on the disk
R="$T/repo"; mkdir -p "$R/pkg/recipes"
printf '<a href="foo-1.2.tar.gz">x</a> <a href="foo-1.10.tar.gz">x</a> <a href="foo-1.9.tar.gz">x</a>\n' > "$T/page_foo.html"
printf '<a href="bar-2.0.tar.gz">x</a>\n' > "$T/page_bar.html"
printf '# foo\n# upstream: html-link file://%s/page_foo.html foo-([0-9.]+)\\.tar\\.gz\nNAME=foo; VER=1.2\n' "$T" > "$R/pkg/recipes/foo.sh"
printf '# bar\n# upstream: html-link file://%s/page_bar.html bar-([0-9.]+)\\.tar\\.gz\nNAME=bar; VER=2.0\n' "$T" > "$R/pkg/recipes/bar.sh"
printf '# baz\nNAME=baz; VER=0.1\n' > "$R/pkg/recipes/baz.sh"
rc=0; out=$("$F" check --repo "$R" 2>&1) || rc=$?
echo "$out" | grep -q "^foo .*1.2 -> 1.10  NEWER" || { echo "fedcpk test: 1.10 must be newer than 1.2 (a number, not text): $out"; exit 1; }
echo "$out" | grep -q "^bar .*2.0  up to date" || { echo "fedcpk test: bar: $out"; exit 1; }
echo "$out" | grep -q "^baz .*no-upstream-line" || { echo "fedcpk test: baz: $out"; exit 1; }
[ "$rc" = 1 ] || { echo "fedcpk test: some newer must exit 1 (got $rc)"; exit 1; }
"$F" check foo --bump --repo "$R" >/dev/null 2>&1 || true
grep -q "VER=1.10" "$R/pkg/recipes/foo.sh" || { echo "fedcpk test: --bump did not write the new VER"; exit 1; }
"$F" check foo bar --json --repo "$R" | python3 -c "import json,sys; d=json.load(sys.stdin); assert [x['status'] for x in d] == ['same','same'], d" || { echo "fedcpk test: --json after the bump"; exit 1; }
rc=0; "$F" check --repo "$T/nothing" >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || { echo "fedcpk test: no repository must exit 2 (got $rc)"; exit 1; }
# new: a recipe from the template, and not over an existing one
"$F" new lua html-link https://example.org/ 'lua-([0-9.]+)' --repo "$R" >/dev/null || { echo "fedcpk test: new"; exit 1; }
grep -q "^# upstream: html-link https://example.org/ lua-" "$R/pkg/recipes/lua.sh" || { echo "fedcpk test: the upstream line of a new recipe"; exit 1; }
rc=0; "$F" new lua html-link x y --repo "$R" >/dev/null 2>&1 || rc=$?
[ "$rc" = 1 ] || { echo "fedcpk test: new over an existing recipe must exit 1 (got $rc)"; exit 1; }
# build and test: a recipe that packs one shell program by hand
printf '#!/bin/sh\nNAME=tiny; VER=0.3\nDIST=$2; mkdir -p "$DIST"; W=$(mktemp -d); mkdir -p $W/usr/bin; printf "#!/bin/sh\\necho tiny 0.3\\n" > $W/usr/bin/tiny; chmod +x $W/usr/bin/tiny\ntar czf "$DIST/tiny-0.3-aarch64.tar.gz" -C $W usr\nprintf "{\\"name\\": \\"tiny\\", \\"version\\": \\"0.3\\", \\"bin\\": [\\"bin/tiny\\"]}" > "$DIST/index-tiny.json"\n' > "$R/pkg/recipes/tiny.sh"
sed -i 's|^DIST=\$2|DIST=$1|' "$R/pkg/recipes/tiny.sh"
"$F" build tiny --dist "$T/out" --repo "$R" >/dev/null 2>&1 || { echo "fedcpk test: build"; exit 1; }
[ -f "$T/out/tiny-0.3-aarch64.tar.gz" ] || { echo "fedcpk test: build made no package"; exit 1; }
"$F" test tiny --dist "$T/out" --repo "$R" | grep -q "ok: tiny 0.3 runs" || { echo "fedcpk test: test"; exit 1; }
rc=0; "$F" build nosuch --dist "$T/out" --repo "$R" >/dev/null 2>&1 || rc=$?
[ "$rc" = 1 ] || { echo "fedcpk test: build of a missing recipe must exit 1 (got $rc)"; exit 1; }
echo "fedcpk tests: ok"
