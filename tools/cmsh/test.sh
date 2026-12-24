#!/bin/sh
# the tests of cmsh (needs jexcmp: JCMP=path)
set -eu
cd "$(dirname "$0")"
export JCMP="${JCMP:-jexcmp}"
sh build.sh > /dev/null
S="$PWD/_out/cmsh"; P=0; F=0
T="$PWD/_out/t"; rm -rf "$T"; mkdir -p "$T"
check () { if [ "$2" = "$3" ]; then echo "PASS  $1"; P=$((P+1)); else echo "FAIL  $1: got [$2] wanted [$3]"; F=$((F+1)); fi; }
printf '#!cmsh\necho hello $1\n' > "$T/a.cm"
check "a .cm script with #!cmsh runs" "$("$S" "$T/a.cm" ana)" "hello ana"
printf 'echo old\n' > "$T/b.jsh"
check "a .jsh script still runs" "$("$S" "$T/b.jsh")" "old"
check "the version" "$("$S" --version)" "cmsh $(cat VERSION)"
check "--words lists the flags" "$("$S" --words | grep -c "^flag")" "4"
check "a wrong flag names cmsh, not jsh" "$("$S" --nope 2>&1 | sed -n 3p | tr -d " ")" "cmsh--nope"
check "-c runs one line" "$("$S" -c 'echo hi')" "hi"
check "h: is home" "$("$S" -c 'cd h:/; pwd')" "h:/"
check "drive new refuses a name of the system" "$("$S" -c 'drive new h /sdcard' 2>&1)" "drive: h is a drive of the system and cannot be changed"
check "drive new refuses a digit" "$("$S" -c 'drive new 3 /sdcard' 2>&1)" "drive: 3 is a drive of the system and cannot be changed"
# the files of a person: the new names, and the old names while the new ones do not exist
H="$T/home"; rm -rf "$H"; mkdir -p "$H"
HOME="$H" "$S" -c 'drive new music /sdcard' > /dev/null 2>&1
check "a new drive is kept in ~/.cmsh_drives" "$(cat "$H/.cmsh_drives" 2>/dev/null | cut -d' ' -f1)" "music"
rm -rf "$H"; mkdir -p "$H"; printf 'old /sdcard\n' > "$H/.jsh_drives"
HOME="$H" "$S" -c 'drive new music /sdcard' > /dev/null 2>&1
check "the old ~/.jsh_drives is used while there is no new file" "$(cut -d' ' -f1 "$H/.jsh_drives" | tr '\n' ' ')" "old music "
check "the prompt path names home h:" "$(HOME="$H" "$S" -c 'cd :/; pwd' 2>&1)" "h:/"
check "the old colour name still works" "$(HOME="$H" JSH_COLOR_MARK=red "$S" -c 'echo ok' 2>&1)" "ok"
check "the new colour name works" "$(HOME="$H" CMSH_COLOR_MARK=red "$S" -c 'echo ok' 2>&1)" "ok"
"$S" --wrong > "$T/w.txt" 2>&1 && R=0 || R=$?
check "a wrong flag is an error" "$R" "2"
# a command that is not found but is a tool of cnf: the hint says  cnf install NAME  (the list is .tools.look next to cmsh)
N="$T/nf"; mkdir -p "$N"; cp "$S" "$N/cmsh"; printf 'mipoo|a tool|net\n' > "$N/.tools.look"
check "a tool of cnf: the hint names cnf install" "$(HOME="$H" "$N/cmsh" -c 'mipoo' 2>&1 | head -1)" "cmsh: mipoo: command not found  (cnf install mipoo)"
# the guess of a folder: cd to a name that is not there says which one was meant (a typo, the case, each part of a path)
G="$T/guess"; mkdir -p "$G/Documents/Pictures" "$G/projects"
check "cd: a typo in a folder" "$(cd "$G" && HOME="$G" "$S" -c 'cd Documets' 2>&1 | head -1)" "cmsh: cd: Documets: no such folder  (did you mean Documents?)"
check "cd: a half-typed folder" "$(cd "$G" && HOME="$G" "$S" -c 'cd proj' 2>&1 | head -1)" "cmsh: cd: proj: no such folder  (did you mean projects?)"
check "cd: the case and each part of a path" "$(cd "$G" && HOME="$G" "$S" -c 'cd documents/pictures' 2>&1 | head -1)" "cmsh: cd: documents/pictures: no such folder  (did you mean Documents/Pictures?)"
check "cd: nothing near says nothing more" "$(cd "$G" && HOME="$G" "$S" -c 'cd zzz' 2>&1 | head -1)" "cmsh: cd: zzz: no such folder"
# Tab in a pty: the best guess, the menu (second Tab), Enter, Esc, drive paths, what is typed most (tab_test.py needs python3)
if command -v python3 >/dev/null 2>&1; then
    python3 tab_test.py "$S" > "$T/tab.txt" 2>&1 && R=0 || R=$?
    [ "$R" = 0 ] && { echo "PASS  Tab: the guess, the menu, the drive paths"; P=$((P+1)); } || { echo "FAIL  Tab: $(cat "$T/tab.txt" | head -3)"; F=$((F+1)); }
fi
# cmf: the settings of the app (the words go to the app as  ESC ] 7777 ; set;KEY;VALUE BEL)
check "cmf set sends the setting to the app" "$(HOME="$H" "$S" -c 'cmf set theme black' | od -An -c | tr -d ' \n')" '033]7777;set;theme;black\a'
check "cmf get asks for a key" "$(HOME="$H" "$S" -c 'cmf get font' | od -An -c | tr -d ' \n')" '033]7777;get;font\a'
check "cmf list" "$(HOME="$H" "$S" -c 'cmf list' | od -An -c | tr -d ' \n')" '033]7777;settings;list\a'
check "cmf with no KEY is a wrong use" "$(HOME="$H" "$S" -c 'cmf set 2>/dev/null; echo $?')" "2"
check "cmf help says it was cnf setting" "$(HOME="$H" "$S" -c 'cmf help' | grep -c 'Was  cnf setting')" "1"
if python3 test_exit.py "$S" > "$T/exit.txt" 2>&1; then P=$((P+1)); else F=$((F+1)); echo "FAIL  exit in a script: $(tail -3 "$T/exit.txt")"; fi
if python3 test_posix.py "$S" > "$T/posix.txt" 2>&1; then P=$((P+1)); else F=$((F+1)); echo "FAIL  differs from bash: $(tail -12 "$T/posix.txt")"; fi
if python3 test_glibc.py "$S" > "$T/glibc.txt" 2>&1; then P=$((P+1)); else F=$((F+1)); echo "FAIL  a glibc program: $(tail -6 "$T/glibc.txt")"; fi
if python3 measure_pty.py "$S" 2>&1 | grep -q "terminal cases: 11 of 11 pass"; then P=$((P+1)); else F=$((F+1)); echo "FAIL  the terminal cases of measure_pty.py (Tab, history, !!, Ctrl-Z, jobs) are not all well"; fi
if python3 multiline_test.py "$S" 2>&1 | tail -1 | awk '/ok|skipped/ {f=1} END{exit !f}'; then P=$((P+1)); else F=$((F+1)); echo "FAIL  a command of several lines (multiline_test.py)"; fi
# parameter expansion and quotes (these were on the list of open bugs of jsh: they work, so they are locked here)
check "\${x%.txt} drops the shortest suffix" "$("$S" -c 'x=file.txt; echo ${x%.txt}')" "file"
check "\${x#file} drops a prefix" "$("$S" -c 'x=file.txt; echo ${x#file}')" ".txt"
check "\${x%%X*} and \${x##*X}: the longest suffix and prefix" "$("$S" -c 'x=aXbXc; echo ${x%%X*} ${x##*X}')" "a c"
check "\${x%.*} and \${x%%.*} on file.tar.gz" "$("$S" -c 'x=file.tar.gz; echo ${x%.*} ${x%%.*}')" "file.tar file"
check "\${#x} is the length" "$("$S" -c 'x=abc; echo ${#x}')" "3"
check "\${x:1:3} is a part" "$("$S" -c 'x=hello; echo ${x:1:3}')" "ell"
check "\${y:-dflt} is the default" "$("$S" -c 'x=${y:-dflt}; echo $x')" "dflt"
check "a quoted ; is text" "$("$S" -c 'echo "a;b"; echo done' | tr '\n' ' ')" "a;b done "
check "a single-quoted ; is text" "$("$S" -c "echo 'a;b' ; echo ok" | tr '\n' ' ')" "a;b ok "
check "arithmetic" "$("$S" -c 'echo $((3*4+1))')" "13"
echo "passed $P, failed $F"
[ "$F" = 0 ]
