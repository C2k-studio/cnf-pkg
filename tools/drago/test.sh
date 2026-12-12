#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
D="$PWD/_out/drago"
[ "$("$D" --version)" = "drago $(cat VERSION)" ] || { echo "drago test: --version differs from VERSION"; exit 1; }
"$D" --help >/dev/null || { echo "drago test: --help"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cd "$T"
python3 -I -c "import sys; sys.stdout.buffer.write(bytes(range(256)) + b'hello world, this is a test string\x00\x01\x02')" > bin1
# hex and info
[ "$("$D" hex bin1 -n 16)" = "00000000: 00 01 02 03 04 05 06 07  08 09 0a 0b 0c 0d 0e 0f  ................" ] || { echo "drago test: hex line"; "$D" hex bin1 -n 16; exit 1; }
"$D" info bin1 | grep -q "unknown (binary data)" || { echo "drago test: info of binary data"; exit 1; }
# find: hex, text, nothing (exit 1)
[ "$("$D" find bin1 0a0b0c)" = "0000000a" ] || { echo "drago test: find hex"; exit 1; }
[ "$("$D" find bin1 s:world)" = "00000106" ] || { echo "drago test: find text: $("$D" find bin1 s:world)"; exit 1; }
rc=0; "$D" find bin1 ffffffff >/dev/null || rc=$?; [ "$rc" = 1 ] || { echo "drago test: find nothing is 1"; exit 1; }
rc=0; "$D" find bin1 zz >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "drago test: a bad pattern is 2"; exit 1; }
# strings
"$D" strings bin1 | grep -q "hello world, this is a test string" || { echo "drago test: strings"; exit 1; }
[ "$("$D" strings bin1 -n 50 | wc -l | tr -d ' ')" = 1 ] || { echo "drago test: strings -n (the 95 printable bytes are one string, the hello text another)"; exit 1; }
# patch: refused without -o or -y; -o makes a copy; -y changes the file and keeps .bak; not past the end
rc=0; "$D" patch bin1 0 ffff >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "drago test: patch needs -o or -y"; exit 1; }
cp bin1 orig; "$D" patch bin1 0x10 "de ad be ef" -o copy >/dev/null
[ "$(cmp orig bin1 && echo same)" = same ] || { echo "drago test: patch -o must not change the file"; exit 1; }
[ "$("$D" hex copy -s 16 -n 4 | cut -d: -f2 | cut -c1-14)" = " de ad be ef  " ] || { echo "drago test: patch -o result: $("$D" hex copy -s 16 -n 4)"; exit 1; }
"$D" patch bin1 16 de >/dev/null 2>&1 && { echo "drago test: patch with -y missing must not work"; exit 1; }
"$D" patch bin1 16 deadbeef -y >/dev/null; [ -f bin1.bak ] && cmp -s bin1.bak orig && cmp -s bin1 copy || { echo "drago test: patch -y keeps .bak and changes the file"; exit 1; }
rc=0; "$D" patch bin1 99999 00 -y >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "drago test: patch past the end is 2"; exit 1; }
# unhex: the text of  drago hex  (xxd style) and plain hex come back as the same bytes
"$D" hex orig > dump.txt; "$D" unhex dump.txt back >/dev/null; cmp -s orig back || { echo "drago test: unhex of a hex dump"; exit 1; }
printf '7f45 4c46\n0201\n' > plain.txt; "$D" unhex plain.txt p.bin >/dev/null; [ "$(od -An -tx1 p.bin | tr -d ' \n')" = "7f454c460201" ] || { echo "drago test: unhex plain"; exit 1; }
# an ELF with sections and symbols, made by clang (skipped when the compiler is not there)
printf 'static int g = 5; int sq(int x){return x*x+g;} int main(void){return sq(3);}\n' > a.c
CL=clang; if ! clang --version >/dev/null 2>&1; then clang() { LD_LIBRARY_PATH="${PREFIX:-/data/data/com.termux/files/usr}/lib" command clang "$@"; }; fi
if clang --target=aarch64-linux-gnu -ffreestanding -nostdlib -static -fuse-ld=lld -O1 -Wl,-e,main a.c -o a.elf 2>/dev/null; then
  "$D" info a.elf | grep -q "ARM64" || { echo "drago test: info of an arm64 ELF"; exit 1; }
  "$D" sections a.elf | grep -q "\.text *PROGBITS" || { echo "drago test: sections .text"; exit 1; }
  "$D" segments a.elf | grep -q "LOAD .*R-X" || { echo "drago test: segments"; exit 1; }
  "$D" symbols a.elf | grep -q "FUNC *GLOBAL sq" || { echo "drago test: symbols sq"; exit 1; }
  "$D" symbols a.elf | grep -q "FUNC *GLOBAL main" || { echo "drago test: symbols main"; exit 1; }
  "$D" disasm a.elf -n 1 2>&1 | grep -qE "^[0-9a-f]{8}:  [0-9a-f]{8}  " || { echo "drago test: disasm of an ELF finds .text"; "$D" disasm a.elf -n 1; exit 1; }
fi
# disasm --raw: exact machine words (add x1,x0,x1 / ret / movz x0,0 / b +0x10), checked against what jexcmp -mc itself says they are
printf '\x01\x00\x01\x8b\xc0\x03\x5f\xd6\x00\x00\x80\xd2\x01\x00\x00\x14' > raw.bin
out=$("$D" disasm raw.bin --raw)
echo "$out" | grep -q "8b010001  add x1, x0, x1" || { echo "drago test: disasm add: $out"; exit 1; }
echo "$out" | grep -q "d65f03c0  ret" || { echo "drago test: disasm ret: $out"; exit 1; }
echo "$out" | grep -q "d2800000  movz x0, 0x00000000" || { echo "drago test: disasm movz: $out"; exit 1; }
echo "$out" | grep -q "14000001  b 0x00000010" || { echo "drago test: disasm b: $out"; exit 1; }
out=$("$D" disasm raw.bin --raw -s 4 -n 1)
echo "$out" | grep -q "^00000004:.*ret" || { echo "drago test: disasm -s 4: $out"; exit 1; }
[ "$("$D" disasm raw.bin --raw -n 1 | wc -l)" = 1 ] || { echo "drago test: disasm -n 1 must stop after one instruction"; exit 1; }
"$D" disasm raw.bin 2>&1 | grep -q "needs an ELF64" || { echo "drago test: disasm without --raw on a non-ELF must say so"; exit 1; }
"$D" disasm raw.bin --raw --arch x86_64 2>&1 | grep -q "only knows --arch arm64" || { echo "drago test: disasm --arch x86_64 must say not yet"; exit 1; }
"$D" disasm raw.bin --raw --addr 0x8 -n 1 2>&1 | grep -q "movz x0, 0x00000000" || { echo "drago test: --addr with --raw is a byte offset into the file"; exit 1; }
echo "drago test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
