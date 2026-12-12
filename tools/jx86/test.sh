#!/bin/sh
# jx86: every test program (freestanding C, built for x86_64 with clang at several optimisation levels) must give the same output and exit code in jx86 as in qemu-x86_64
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
CLI_DIR="$PWD"
J="$PWD/_out/jx86"
# on a phone the clang of Termux may not find libffi: give it the library folder (only for clang)
if ! clang --version >/dev/null 2>&1 && [ -d "${PREFIX:-/data/data/com.termux/files/usr}/lib" ]; then CLANG_LIB="${PREFIX:-/data/data/com.termux/files/usr}/lib"; clang() { LD_LIBRARY_PATH="$CLANG_LIB" command clang "$@"; }; fi
[ "$($J --version)" = "jx86 $(cat VERSION)" ] || { echo "jx86 test: --version differs from VERSION"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
ok=0; bad=0
for src in tests/t*.c tests/f*.c; do
    name=$(basename "$src" .c)
    case $name in t5*|t6*|t7*) nosse="";; *) nosse="-mno-sse -mno-mmx";; esac
    for opt in -O0 -O1 -O2 -O3 -Os; do
        clang --target=x86_64-linux-gnu -ffreestanding -fno-builtin -fno-stack-protector -fno-pic $nosse -mno-avx -nostdlib -static -fuse-ld=lld $opt -Itests "$src" -o "$T/p" 2>"$T/cc.err" || { echo "FAIL  $name $opt (compile)"; head -3 "$T/cc.err"; bad=$((bad+1)); continue; }
        e=0; qemu-x86_64 "$T/p" > "$T/q.out" 2>/dev/null || e=$?
        g=0; timeout 120 "$J" "$T/p" > "$T/j.out" 2> "$T/j.err" || g=$?
        if [ "$e" = "$g" ] && cmp -s "$T/q.out" "$T/j.out"; then ok=$((ok+1)); echo "PASS  $name $opt ($(wc -l < "$T/q.out") lines, exit $e)"; else bad=$((bad+1)); echo "FAIL  $name $opt: qemu exit $e, jx86 exit $g"; head -2 "$T/j.err"; diff "$T/q.out" "$T/j.out" | head -4; fi
    done
done
# arm64: the same programs built for aarch64 (no floating point yet: -mgeneral-regs-only) must give the same output as a native run (this machine is arm64) or qemu-aarch64
RUN64=""
if [ "$(uname -m)" = aarch64 ]; then RUN64=""; elif command -v qemu-aarch64 >/dev/null 2>&1; then RUN64="qemu-aarch64"; else RUN64="none"; fi
if [ "$RUN64" != none ]; then
  for src in tests/t1_arith.c tests/t2_calls.c tests/t3_arrays.c tests/t4_bits.c tests/a64_ops.c tests/f1_files.c; do
    name=$(basename "$src" .c)
    for opt in -O0 -O1 -O2 -O3 -Os; do
        clang --target=aarch64-linux-gnu -ffreestanding -fno-builtin -fno-stack-protector -fno-pic -mgeneral-regs-only -nostdlib -static -fuse-ld=lld $opt -Itests "$src" -o "$T/a" 2>"$T/cc.err" || { echo "FAIL  $name arm64 $opt (compile)"; head -3 "$T/cc.err"; bad=$((bad+1)); continue; }
        e=0; $RUN64 "$T/a" > "$T/q.out" 2>/dev/null || e=$?
        g=0; timeout 300 "$J" "$T/a" > "$T/j.out" 2> "$T/j.err" || g=$?
        if [ "$e" = "$g" ] && cmp -s "$T/q.out" "$T/j.out"; then ok=$((ok+1)); echo "PASS  $name arm64 $opt ($(wc -l < "$T/q.out") lines, exit $e)"; else bad=$((bad+1)); echo "FAIL  $name arm64 $opt: native exit $e, jx86 exit $g"; head -2 "$T/j.err"; diff "$T/q.out" "$T/j.out" | head -4; fi
    done
  done
fi
# a .jex source is built and run; the demo; the report in words (skipped without the compiler)
if command -v jexcmp >/dev/null 2>&1; then
  printf '#import <stdlib>\nfnv main() { int s = 0; for i in 0..100 { s += i; } jout << "sum " << s << "\\n"; }\n' > "$T/h.jex"
  [ "$(TMPDIR="$T" "$J" "$T/h.jex" 2>&1)" = "sum 4950" ] || { echo "jx86 test: a .jex file is built and run (and nothing else is printed)"; exit 1; }
  TMPDIR="$T" "$J" stats "$T/h.jex" 2>&1 >/dev/null | grep -q "branch (if)" || { echo "jx86 test: stats says the kinds in words"; exit 1; }
  TMPDIR="$T" "$J" demo 2>/dev/null | grep -q "sum of the primes below 2000: 277050" || { echo "jx86 test: demo"; exit 1; }
  ls "$T" | grep -q "jx86_prog_" && { echo "jx86 test: the built program must be deleted"; exit 1; }
  printf '#import <stdlib>\nfnv main() { double d = 1.5; jout << d * 2.0 << "\\n"; }\n' > "$T/f.jex"
  TMPDIR="$T" "$J" "$T/f.jex" 2>&1 | grep -q "floating point" || { echo "jx86 test: floating point is told clearly"; exit 1; }
fi
# the commands: help, cpus, info, run, stats, trace
"$J" help | grep -q "run PROG" || { echo "jx86 test: help"; exit 1; }
"$J" cpus | grep -q "^x86-64" && "$J" cpus | grep -q "^arm64" || { echo "jx86 test: cpus"; exit 1; }
rc=0; "$J" nothing-here >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "jx86 test: a missing program is 2"; exit 1; }
rc=0; "$J" info tests/rt.h >/dev/null || rc=$?; [ "$rc" = 1 ] || { echo "jx86 test: info of a non-program is 1"; exit 1; }
if clang --target=aarch64-linux-gnu -ffreestanding -fno-builtin -fno-stack-protector -fno-pic -mgeneral-regs-only -nostdlib -static -fuse-ld=lld -O1 -Itests tests/t2_calls.c -o "$T/cli64" 2>/dev/null && clang --target=x86_64-linux-gnu -ffreestanding -fno-builtin -fno-stack-protector -fno-pic -nostdlib -static -fuse-ld=lld -O1 -Itests tests/t2_calls.c -o "$T/cli86" 2>/dev/null; then
  "$J" info "$T/cli64" | grep -q "cpu       arm64" && "$J" info "$T/cli64" | grep -q "can run   yes" || { echo "jx86 test: info of an arm64 program"; exit 1; }
  "$J" info "$T/cli86" | grep -q "cpu       x86-64" || { echo "jx86 test: info of an x86-64 program"; exit 1; }
  [ "$("$J" run "$T/cli86" | head -1)" = "$("$J" "$T/cli86" | head -1)" ] || { echo "jx86 test: run is the same as the plain form"; exit 1; }
  "$J" stats "$T/cli86" 2>&1 >/dev/null | grep -q "instructions in" || { echo "jx86 test: stats says the speed"; exit 1; }
  [ "$("$J" trace "$T/cli64" 3 2>&1 | wc -l | tr -d ' ')" = 3 ] || { echo "jx86 test: trace N prints N lines"; exit 1; }
fi
[ -x /system/bin/sh ] && { rc=0; "$J" info /system/bin/sh | grep -q "can run   no" || { echo "jx86 test: a dynamic program: can run no"; exit 1; }; }
echo "passed $ok, failed $bad"; [ $bad = 0 ]
sh "$CLI_DIR/test_cli.sh" || exit 1
