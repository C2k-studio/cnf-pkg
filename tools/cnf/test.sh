#!/bin/sh
# test.sh [JCMP]: builds cnf and checks the help pages and the message of a wrong word (docs/CLI-STANDARD.md in the compiler repository)
set -eu
export J2K_PATH="${J2K_PATH:-$HOME/Jcmp-libs/libs}"
cd "$(dirname "$0")"
JCMP=${1:-jexcmp}
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
"$JCMP" cnf.jex -o "$T/cnf" > "$T/build.txt" 2>&1 || { cat "$T/build.txt"; echo "cnf test: it does not build"; exit 1; }
E="$T/cnf"
"$E" install > "$T/bare.txt" 2>&1 && { echo "cnf test: bare install must exit 2"; exit 1; }; grep -q "missing operand" "$T/bare.txt" && grep -q "cnf help install" "$T/bare.txt" || { echo "cnf test: bare install says what is missing"; exit 1; }
# an install of ONE tool (a local fixture: JCMPTOOLS_RAW / JCMPTOOLS_DL): it once panicked ("the String is null") because the picture of the install was not started for a single tool
FX="$T/fx"; mkdir -p "$FX/dl/zz-v0.0.1" "$FX/raw" "$FX/bin"
printf '#!/bin/sh\necho "zz 0.0.1"\n' > "$FX/dl/zz-v0.0.1/zz"; chmod +x "$FX/dl/zz-v0.0.1/zz"
( cd "$FX/dl/zz-v0.0.1" && sha256sum zz > SHA256SUMS )
printf 'zz|a test tool|basics\n' > "$FX/raw/tools.txt"; printf 'zz 0.0.1\n' > "$FX/raw/versions.txt"
cp "$E" "$FX/bin/cnf"
out=$( cd "$FX/bin" && JCMPTOOLS_RAW="file://$FX/raw" JCMPTOOLS_DL="file://$FX/dl" ./cnf install zz -y 2>&1 ) || { echo "cnf test: install of one tool: $out"; exit 1; }
echo "$out" | grep -q "installed zz 0.0.1" && [ -x "$FX/bin/zz" ] || { echo "cnf test: install of one tool did not install: $out"; exit 1; }
python3 test_sort.py "$E" || { echo "cnf test: a list is not A to Z"; exit 1; }
python3 test_hostile.py "$E" || { echo "cnf test: a hostile package was installed"; exit 1; }
python3 test_lock.py "$E" || { echo "cnf test: the radar that locks on, the red question, the install"; exit 1; }
python3 test_pkgscan.py "$E" || { echo "cnf test: scanup and search look at the packages"; exit 1; }
python3 test_unstall.py "$E" || { echo "cnf test: unstall asks about the data that cannot be made again"; exit 1; }
python3 test_noisy.py "$E" || { echo "cnf test: the text of a tool breaks the picture"; exit 1; }
python3 test_bugs.py "$E" || { echo "cnf test: scanbug and report"; exit 1; }
python3 test_install.py "$E" || { echo "cnf test: install.sh and cnf install against a local fixture"; exit 1; }
python3 test_cnfdb.py "$E" || { echo "cnf test: cnf install FILE.cnfpkg, files, which, verify, rollback"; exit 1; }
python3 test_recipe.py "$E" || { echo "cnf test: cnf build --recipe"; exit 1; }
sh test_completion.sh "$E" || { echo "cnf test: cnf completion"; exit 1; }
python3 test_complete.py "$E" || { echo "cnf test: cnf --complete (the words for Tab)"; exit 1; }
"$E" --version | grep -q "^cnf " || { echo "cnf test: --version"; exit 1; }
for c in prepare scanup scanbug report diroot cpk clean autoremove verify repo checkup history install update unstall search list tools pack doctor setting theme font app restart run info perm; do
    "$E" help $c > "$T/h1.txt" 2>&1 || { echo "cnf test: help $c does not exit 0"; exit 1; }
    "$E" $c --help > "$T/h2.txt" 2>&1 || { echo "cnf test: $c --help does not exit 0"; exit 1; }
    cmp -s "$T/h1.txt" "$T/h2.txt" || { echo "cnf test: help $c differs from $c --help"; exit 1; }
    grep -q "^USAGE" "$T/h1.txt" || { echo "cnf test: the page of $c has no USAGE"; exit 1; }
done
rc=0; got=$("$E" instal 2>&1) || rc=$?
[ "$rc" = 2 ] || { echo "cnf test: a wrong command must exit 2 (got $rc)"; exit 1; }
case "$got" in *'unknown command "instal"'*'^^^^^^'*'did you mean:  cnf install'*'commands: '*) ;; *) echo "cnf test: the message of a wrong command: $got"; exit 1 ;; esac
rc=0; "$E" help nosuch >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || { echo "cnf test: help of a page that does not exist must exit 2"; exit 1; }
# history: a hand-made log next to a copy of ex; undo of an install removes the tool, and the log shrinks
H="$T/hist"; mkdir -p "$H"; cp "$E" "$H/cnf"; printf '#!/bin/sh\n' > "$H/fake"; chmod +x "$H/fake"
echo "1 install fake 1.0 " > "$H/.cnf-history"
got=$("$H/cnf" history 2>&1); case "$got" in *"install fake 1.0"*) ;; *) echo "cnf test: history does not list the line: $got"; exit 1 ;; esac
got=$("$H/cnf" history undo 2>&1); [ ! -e "$H/fake" ] || { echo "cnf test: history undo did not remove the tool: $got"; exit 1; }
echo "2 upgrade fake 2.0 1.0" > "$H/.cnf-history"
rc=0; "$H/cnf" history undo >/dev/null 2>&1 || rc=$?
[ "$rc" = 1 ] || { echo "cnf test: history undo of an upgrade must say it cannot (exit 1, got $rc)"; exit 1; }
# clean all and autoremove: leftovers and markers of tools that are gone
touch "$H/.fake.new" "$H/.gone.version"
"$H/cnf" clean all -y >/dev/null 2>&1; [ ! -e "$H/.fake.new" ] || { echo "cnf test: clean all left a leftover"; exit 1; }
"$H/cnf" autoremove -y >/dev/null 2>&1; [ ! -e "$H/.gone.version" ] || { echo "cnf test: autoremove left a marker"; exit 1; }
"$H/cnf" repo | grep -q "releases:" || { echo "cnf test: repo does not show the releases"; exit 1; }
# .cpk: pack, verify, extract (same bytes, a program stays a program), a damaged file is refused, a path with .. is refused
P="$T/pk"; mkdir -p "$P/in/bin" "$P/in/share"; printf 'hello\n' > "$P/in/bin/top"; printf 'man\n' > "$P/in/share/top.1"; printf 'name top\nversion 0.3.0\n' > "$P/m.txt"
"$E" cpk pack "$P/in" "$P/m.txt" "$P/top.cpk" >/dev/null || { echo "cnf test: cpk pack failed"; exit 1; }
"$E" cpk verify "$P/top.cpk" >/dev/null || { echo "cnf test: cpk verify of a good file failed"; exit 1; }
"$E" cpk extract "$P/top.cpk" "$P/out" >/dev/null || { echo "cnf test: cpk extract failed"; exit 1; }
cmp -s "$P/in/bin/top" "$P/out/bin/top" && [ -x "$P/out/bin/top" ] || { echo "cnf test: cpk extract: the bytes or the x bit differ"; exit 1; }
printf 'X' | dd of="$P/top.cpk" bs=1 seek=40 conv=notrunc 2>/dev/null
rc=0; "$E" cpk verify "$P/top.cpk" >/dev/null 2>&1 || rc=$?
[ "$rc" = 1 ] || { echo "cnf test: a damaged .cpk must be refused (exit 1, got $rc)"; exit 1; }
"$E" diroot | grep -q "^r:/" || { echo "cnf test: diroot does not show the root"; exit 1; }
# the old name is gone: a file ex beside cnf is taken away at the first run, with a line that says so
O="$T/old"; mkdir -p "$O"; cp "$E" "$O/cnf"; printf '#!/bin/sh\n' > "$O/ex"; chmod +x "$O/ex"
got=$("$O/cnf" repo 2>&1); case "$got" in *"old name ex is gone"*"releases:"*) ;; *) echo "cnf test: the old ex was not taken away: $got"; exit 1 ;; esac
[ ! -e "$O/ex" ] || { echo "cnf test: ex is still there"; exit 1; }
# the guess of a wrong word: 25 typos, the first name must be the right one in at least 24
good=0; total=0
while read w want; do
    total=$((total+1))
    got=$("$E" $w 2>&1 | grep -a "did you mean" | head -1 | sed 's/.*did you mean: *cnf //'); first=${got%%,*}
    [ "$first" = "$want" ] && good=$((good+1))
done <<'TYPOS'
instal install
isntall install
instlal install
inst install
instll install
unistall unstall
unstal unstall
serach search
seach search
seacrh search
udpate update
updat update
upgade upgrade
upgrad upgrade
chekup checkup
chekcup checkup
histroy history
hisotry history
verfiy verify
verfy verify
autoremov autoremove
doctr doctor
docter doctor
lst list
tols tools
TYPOS
[ "$good" -ge 24 ] || { echo "cnf test: the guess of words: only $good of $total are right"; exit 1; }
# install --all is a flag; the word all is not a tool
rc=0; "$E" install all >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || { echo "cnf test: install all must say it is a flag (exit 2, got $rc)"; exit 1; }
"$E" --words | grep -q "^cmd   install" || { echo "cnf test: --words has no install"; exit 1; }
"$E" --words | grep -q "^flag  install --all" || { echo "cnf test: --words has no --all"; exit 1; }
"$E" setting list 2>&1 | grep -q "cmf set KEY VALUE" || { echo "cnf test: setting does not name cmf"; exit 1; }
"$E" restart 2>&1 | grep -q "cmsh 0.1.4 or newer" || { echo "cnf test: restart names cmsh"; exit 1; }
if "$E" restart 2>&1 | grep -q "jsh"; then echo "cnf test: restart still names jsh"; exit 1; fi
echo "cnf tests: ok"
# a folder with the name of a tool does not hide the tool; a link is not a name
D=$(mktemp -d); mkdir "$D/nginx"
( cd "$D"
  out=$("$E" install nginx 2>&1 || true); case "$out" in *"cannot read"*) echo "cnf test: a folder named nginx hid the tool"; exit 1 ;; esac
  rc=0; out=$("$E" install https://example.org/x 2>&1) || rc=$?; [ "$rc" = 1 ] || { echo "cnf test: a link must exit 1 (got $rc)"; exit 1; }
  case "$out" in *"a link is not a name"*) ;; *) echo "cnf test: a link must say so: $out"; exit 1 ;; esac )
rm -rf "$D"
