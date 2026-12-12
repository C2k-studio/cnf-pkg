#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
P="$PWD/_out/todo"
[ "$("$P" --version)" = "todo $(cat VERSION)" ] || { echo "todo test: --version differs from VERSION"; exit 1; }
"$P" --help >/dev/null || { echo "todo test: --help"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export TODO_FILE="$T/list.txt"
fail() { echo "todo test: $1"; [ -f "$TODO_FILE" ] && cat "$TODO_FILE"; exit 1; }
want() { [ "$2" = "$3" ] || { echo "todo test: $1"; echo "--- wanted"; echo "$2"; echo "--- got"; echo "$3"; exit 1; }; }
want "an empty list says what to do" "nothing to do   (todo add WHAT)" "$("$P")"
want "add" "added 1: buy milk" "$("$P" add buy milk)"
"$P" add 'call "mom" at 5' >/dev/null
"$P" add อ่านหนังสือ >/dev/null
want "the list" '1 [ ] buy milk
2 [ ] call "mom" at 5
3 [ ] อ่านหนังสือ' "$("$P")"
want "done" 'done 2: call "mom" at 5' "$("$P" done 2)"
want "the done ones are not in the plain list; numbers stay" '1 [ ] buy milk
3 [ ] อ่านหนังสือ' "$("$P")"
want "all" '1 [ ] buy milk
2 [x] call "mom" at 5
3 [ ] อ่านหนังสือ' "$("$P" all)"
want "several at once" 'done 1: buy milk
done 3: อ่านหนังสือ' "$("$P" done 1 3)"
want "all done" "all 3 done   (todo all shows them, todo clear removes them)" "$("$P")"
want "undo" "open 1: buy milk" "$("$P" undo 1)"
want "find" '2 [x] call "mom" at 5' "$("$P" find MOM)"
want "clear" "removed 2 that were done" "$("$P" clear)"
want "left" "1 [ ] buy milk" "$("$P" all)"
want "rm" "removed 1: buy milk" "$("$P" rm 1)"
"$P" add one >/dev/null; "$P" add two >/dev/null; "$P" add three >/dev/null
want "rm of two numbers means the lines as they were shown" 'removed 1: one
removed 3: three' "$("$P" rm 1 3)"
want "left after rm" "1 [ ] two" "$("$P")"
rc=0; "$P" done 9 >/dev/null 2>&1 || rc=$?; [ $rc = 1 ] || fail "a number that is not there must fail"
rc=0; "$P" done 1 9 >/dev/null 2>&1 || rc=$?; [ $rc = 1 ] || fail "one wrong number refuses all"
want "nothing was changed" "1 [ ] two" "$("$P")"
rc=0; "$P" done x >/dev/null 2>&1 || rc=$?; [ $rc = 2 ] || fail "a word for a number"
rc=0; "$P" add >/dev/null 2>&1 || rc=$?; [ $rc = 2 ] || fail "add without words"
rc=0; "$P" nonsense >/dev/null 2>&1 || rc=$?; [ $rc = 2 ] || fail "an unknown word"
printf 'a line written by hand\n[x] by hand too\n\n' >> "$TODO_FILE"
want "lines written by hand are items" '1 [ ] two
2 [ ] a line written by hand
3 [x] by hand too' "$("$P" all)"
"$P" add "$(printf 'two\nlines')" >/dev/null; want "one item is one line" "4 [ ] two lines" "$("$P" find lines)"
export TODO_FILE="$T/no/folder/list.txt"
rc=0; "$P" add x >/dev/null 2>&1 || rc=$?; [ $rc = 1 ] || fail "a file that cannot be written must fail"
unset TODO_FILE
HOME="$T" "$P" add at home >/dev/null; [ "$(cat "$T/.todo.txt")" = "[ ] at home" ] || fail "the file in the home folder"
echo "todo tests: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
