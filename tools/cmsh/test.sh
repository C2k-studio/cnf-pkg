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
check "-c runs one line" "$("$S" -c 'echo hi')" "hi"
check "h: is home" "$("$S" -c 'cd h:/; pwd')" "h:/"
check "drive new refuses a name of the system" "$("$S" -c 'drive new h /sdcard' 2>&1)" "drive: h is a drive of the system and cannot be changed"
check "drive new refuses a digit" "$("$S" -c 'drive new 3 /sdcard' 2>&1)" "drive: 3 is a drive of the system and cannot be changed"
"$S" --wrong > "$T/w.txt" 2>&1 && R=0 || R=$?
check "a wrong flag is an error" "$R" "2"
echo "passed $P, failed $F"
[ "$F" = 0 ]
