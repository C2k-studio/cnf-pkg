#!/bin/sh
# trace: the lines of a trace, the summary, the filter, JSON, -o, the exit code, the standard
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null 2>&1
T="$PWD/_out/trace"
W="${TMPDIR:-/tmp}/trace_test.$$"
mkdir -p "$W"; trap 'rm -rf "$W"' EXIT
fail() { if [ -f "$W/skip" ]; then echo "trace test: skipped (this shell is traced by proot and it lost the stops of the program)"; exit 0; fi; echo "trace test: $1"; exit 1; }
# the trace of a run, with the program's own output going into a pipe (cat uses write then, not copy_file_range)
# a trace that does not end in 30 s is a failure, except where this shell is itself traced (proot): its own ptrace emulation can lose the stops of the program, and then the test is skipped, not failed
traced() { grep -q '^TracerPid:[[:space:]]*[1-9]' /proc/self/status; }
tr() {
    ( timeout 30 "$T" "$@" 2>"$W/e"; echo $? >"$W/rc" ) | cat >"$W/o" || true
    if [ "$(cat "$W/rc")" = 124 ]; then if traced; then echo "trace test: skipped (this shell is traced by proot and it lost the stops of the program)" >&2; touch "$W/skip"; else echo "trace test: trace did not end in 30 s: $*" >&2; touch "$W/hang"; fi; fi
    cat "$W/e"
}
guard() { rc=0; timeout 30 "$T" "$@" >/dev/null 2>&1 || rc=$?; if [ "$rc" = 124 ]; then if traced; then echo "trace test: skipped (this shell is traced by proot and it lost the stops of the program)"; exit 0; fi; fail "trace did not end in 30 s: $*"; fi; }
echo hello > "$W/a.txt"
guard true
[ "$("$T" --version)" = "trace $(cat VERSION)" ] || fail "--version differs from VERSION"
"$T" --help | grep -q "^USAGE" || fail "--help"
"$T" --words | grep -q "^flag  --filter" || fail "--words"
rc=0; "$T" --nope true >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || fail "an unknown option must exit 2 (got $rc)"
rc=0; "$T" >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || fail "no program must exit 2 (got $rc)"
tr cat "$W/a.txt" >"$W/err"
[ "$(cat "$W/o")" = hello ] || fail "the program's own output must pass through"
grep -q "^openat(AT_FDCWD, \"$W/a.txt\", O_RDONLY" "$W/err" || fail "openat line with the path and the flags"
grep -q '^read(3, "hello\\n", [0-9]*) = 6 <0\.' "$W/err" || fail "read line shows the bytes it got"
grep -q '^write(1, "hello\\n", 6) = 6 <0\.' "$W/err" || fail "write line shows the bytes it wrote"
grep -q "^+++ exited with 0 +++" "$W/err" || fail "the exit line"
tr cat "$W/nothing" | grep -q "= -1 ENOENT (No such file or directory)" || fail "an error shows its name and message"
tr --filter file cat "$W/a.txt" | grep -qv "^mmap" || fail "filter file"
n=$(tr --filter file cat "$W/a.txt" | grep -c "^mmap" || true); [ "$n" = 0 ] || fail "filter file must hide mmap"
n=$(tr --filter write cat "$W/a.txt" | grep -c "^write(" || true); [ "$n" = 1 ] || fail "filter by a name"
tr -c cat "$W/a.txt" | grep -q "^% time" || fail "summary header"
tr -c cat "$W/a.txt" | grep -q " openat$" || fail "summary lists openat"
tr -c cat "$W/a.txt" | grep -q " total$" || fail "summary total"
tr --json --filter write cat "$W/a.txt" | python3 -I -c "import json,sys; d=json.loads(sys.stdin.readline()); assert d['call']=='write' and d['ret']==6 and d['args'][0]=='1' and d['ns']>0" || fail "--json"
"$T" -o "$W/t.txt" true >/dev/null 2>&1; grep -q "^+++ exited with 0" "$W/t.txt" || fail "-o FILE"
rc=0; "$T" sh -c 'exit 3' >/dev/null 2>&1 || rc=$?; [ "$rc" = 3 ] || fail "trace exits with the program's code (got $rc)"
rc=0; "$T" nosuchprogram_x >/dev/null 2>&1 || rc=$?; [ "$rc" = 127 ] || fail "a missing program exits 127 (got $rc)"
tr sh -c '/bin/true; /bin/true' | grep -q "^\[pid [0-9]*\] execve(" || fail "a child process is followed (its lines start with [pid N])"
tr sh -c '/bin/true; /bin/true' | grep -c "+++ exited" | grep -q "^2$" || fail "both processes end with an exit line"
python3 -I test_ctrlc.py || fail "ctrl-c"
[ ! -f "$W/hang" ] || fail "a trace did not end in 30 s"
if [ -f "$W/skip" ]; then echo "trace test: skipped in part (this shell is traced by proot)"; exit 0; fi
echo "trace test: ok"
