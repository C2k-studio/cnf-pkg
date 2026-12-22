#!/bin/sh
# ask: finds the right passage in a folder of texts, English and Thai, and says so when nothing is found
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
N="$PWD/_out/ask"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
[ "$("$N" --version)" = "ask $(cat VERSION)" ] || { echo "ask test: version"; exit 1; }
"$N" --words | head -1 | grep -q "^# ask $(cat VERSION)$" && "$N" --words | grep -q "^flag  -n" || { echo "ask test: --words (design 46)"; exit 1; }
printf '# Files\n\nTo open a file use Fs::read.\n\nA file closes at the end.\n' > "$T/files.md"
printf '# Math\n\nMath::sqrt gives the square root of a number.\n' > "$T/math.md"
printf '# ไทย\n\nการเปิดไฟล์ใช้ Fs::read\n' > "$T/thai.md"
"$N" -d "$T" -n 1 square root | grep -q "math.md" || { echo "ask test: square root"; exit 1; }
"$N" -d "$T" -n 1 open a file | grep -q "files.md" || { echo "ask test: open a file"; exit 1; }
"$N" -d "$T" -n 1 เปิดไฟล์ | grep -q "thai.md" || { echo "ask test: thai"; exit 1; }
if "$N" -d "$T" zzzzqqq > /dev/null; then echo "ask test: a question with no answer must fail"; exit 1; fi
# docs/CLI-STANDARD.md: --help on the standard output (exit 0), a wrong flag is marked with the word that was meant (exit 2)
"$N" --help | grep -q "^USAGE   ask" || { echo "ask test: --help"; exit 1; }
rc=0; got=$("$N" --hlep 2>&1) || rc=$?
[ "$rc" = 2 ] || { echo "ask test: a wrong flag must exit 2 (got $rc)"; exit 1; }
case "$got" in *'unknown flag "--hlep"'*'^^^^^^'*'did you mean:  ask --help'*) ;; *) echo "ask test: the message of a wrong flag: $got"; exit 1 ;; esac
# a long unknown flag is a wrong flag too (it was taken for a word of the question when it was 12 letters or more)
rc=0; got=$("$N" --no-such-option-xyz 2>&1) || rc=$?
[ "$rc" = 2 ] || { echo "ask test: a long wrong flag must exit 2 (got $rc)"; exit 1; }
case "$got" in *'unknown flag "--no-such-option-xyz"'*) ;; *) echo "ask test: the message of a long wrong flag: $got"; exit 1 ;; esac
echo "ask test: ok"
