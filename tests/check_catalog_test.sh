#!/bin/sh
# tests/check_catalog_test.sh: the catalog check (check_catalog.sh) is tested with a small catalog made here, in a temporary folder:
#   * a clean copy must exit 0 with "0 problems";
#   * the same copy with 6 planted errors must print EXACTLY these 6 PROBLEM lines (written by hand below) and exit 1.
# The expected lines come from this file, not from the script under test. Run: sh tests/check_catalog_test.sh
set -eu
HERE=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "check_catalog test: $1"; exit 1; }

make_catalog() {          # make_catalog DIR: six tools aa bb cc dd ee ff, everything right
    d="$1"; mkdir -p "$d"; cp "$HERE/check_catalog.sh" "$d/"
    : > "$d/tools.txt"; : > "$d/versions.txt"
    printf '# the tools\n' > "$d/tools.txt"
    printf '# Tools\n\n| Tool | What |\n|---|---|\n' > "$d/README.md"
    for n in aa bb cc dd ee ff; do
        printf '%s|the tool %s|basics\n' "$n" "$n" >> "$d/tools.txt"
        printf '%s 0.1.0\n' "$n" >> "$d/versions.txt"
        printf '| [%s](tools/%s/README.md) | the tool %s |\n' "$n" "$n" "$n" >> "$d/README.md"
        mkdir -p "$d/tools/$n"
        printf '# %s\n' "$n" > "$d/tools/$n/README.md"
        printf '0.1.0\n' > "$d/tools/$n/VERSION"
        printf '# changelog\n\n## Unreleased\n\n## 0.1.0 (2026-01-01)\n* first\n' > "$d/tools/$n/CHANGELOG.md"
    done
}

# 1. the clean copy
make_catalog "$T/clean"
out=$(cd "$T/clean" && sh check_catalog.sh) && rc=0 || rc=$?
[ "$rc" = 0 ] || fail "the clean catalog must exit 0, it exited $rc: $out"
echo "$out" | tail -1 | grep -q '^catalog: 6 tools, 0 problems, 6 notes$' || fail "the clean catalog: the last line is '$(echo "$out" | tail -1)' (want: catalog: 6 tools, 0 problems, 6 notes: the 6 install scripts are not there: only notes)"

# 2. the 6 planted errors
make_catalog "$T/bad"
cd "$T/bad"
# (1) a tool not in a-z order in tools.txt: dd and ee swap
awk -F'|' '$1=="dd"{d=$0; next} $1=="ee"{print; print d; next} {print}' tools.txt > t2 && mv t2 tools.txt
# (2) a missing page
rm tools/bb/README.md
# (3) a wrong version in versions.txt
sed 's/^cc 0.1.0$/cc 0.2.0/' versions.txt > v2 && mv v2 versions.txt
# (4) a row of the README table without its last |   (the row of ff)
sed 's/^\(| \[ff\](tools\/ff\/README.md) | the tool ff \)|$/\1/' README.md > r2 && mv r2 README.md
LN=$(awk '/^\| \[ff\]/{print NR}' README.md)
# (5) a missing row in the README: aa
awk '!/^\| \[aa\]/' README.md > r2 && mv r2 README.md
LN=$(awk '/^\| \[ff\]/{print NR}' README.md)          # ff moved up by one line after the row of aa was taken out
# (6) a CHANGELOG whose first numbered heading is another version
printf '# changelog\n\n## 0.0.9 (2026-01-01)\n* old\n' > tools/ee/CHANGELOG.md
out=$(sh check_catalog.sh) && rc=0 || rc=$?
[ "$rc" = 1 ] || fail "the catalog with errors must exit 1, it exited $rc"
got=$(echo "$out" | awk '/^PROBLEM /' | sort)
want=$(printf '%s\n' \
  "PROBLEM aa: no row in the table of README.md" \
  "PROBLEM bb: tools/bb/README.md does not exist" \
  "PROBLEM cc: versions.txt says 0.2.0, tools/cc/VERSION says 0.1.0" \
  "PROBLEM dd: tools.txt is not in a-z order: 'dd' comes after 'ee'" \
  "PROBLEM ee: the first heading of tools/ee/CHANGELOG.md is '## 0.0.9 (2026-01-01)', VERSION is 0.1.0" \
  "PROBLEM ff: README.md line $LN: a missing '|'" | sort)
[ "$got" = "$want" ] || fail "the 6 planted errors were not reported exactly.
want:
$want
got:
$got"
echo "$out" | tail -1 | grep -q '^catalog: 6 tools, 6 problems, ' || fail "the last line is '$(echo "$out" | tail -1)'"
echo "check_catalog test: ok (a clean catalog exits 0; 6 planted errors are reported exactly, exit 1)"
