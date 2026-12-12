#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
H="$PWD/_out/hash"
[ "$("$H" --version)" = "hash $(cat VERSION)" ] || { echo "hash test: --version differs from VERSION"; exit 1; }
"$H" --help >/dev/null || { echo "hash test: --help"; exit 1; }
# the known values
[ "$("$H" -a md5 -s abc | cut -d' ' -f1)" = 900150983cd24fb0d6963f7d28e17f72 ] || { echo "hash test: md5 abc"; exit 1; }
[ "$("$H" -a sha1 -s abc | cut -d' ' -f1)" = a9993e364706816aba3e25717850c26c9cd0d89d ] || { echo "hash test: sha1 abc"; exit 1; }
[ "$("$H" -s abc | cut -d' ' -f1)" = ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad ] || { echo "hash test: sha256 abc"; exit 1; }
[ "$("$H" -a crc32 -s abc | cut -d' ' -f1)" = 352441c2 ] || { echo "hash test: crc32 abc"; exit 1; }
[ "$(printf '' | "$H" -a sha256 | cut -d' ' -f1)" = e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855 ] || { echo "hash test: sha256 of nothing"; exit 1; }
# many sizes against python (padding at 55, 56, 63, 64, 111, 112, 127, 128 bytes, and some more)
T=$(mktemp -d)
for n in 0 1 55 56 57 63 64 65 111 112 113 127 128 129 1000 4097; do
  python3 -I -c "import os,sys; sys.stdout.buffer.write(bytes((i*37+11)&255 for i in range($n)))" > "$T/f$n"
  exp=$(python3 -I -c "import hashlib,zlib,sys; d=open('$T/f$n','rb').read(); print(hashlib.md5(d).hexdigest(), hashlib.sha1(d).hexdigest(), hashlib.sha256(d).hexdigest(), hashlib.sha512(d).hexdigest(), '%08x' % zlib.crc32(d))")
  got=$("$H" -a all "$T/f$n" | awk '{printf "%s ", $2}' | sed 's/ $//')
  [ "$exp" = "$got" ] || { echo "hash test: size $n differs from python"; echo " $exp"; echo " $got"; exit 1; }
done
# check and identify
"$H" -c 900150983cd24fb0d6963f7d28e17f72 -a md5 -s abc >/dev/null || { echo "hash test: -c on a match"; exit 1; }
rc=0; "$H" -c 00 -a md5 -s abc >/dev/null || rc=$?; [ "$rc" = 1 ] || { echo "hash test: -c on a mismatch must be 1"; exit 1; }
"$H" --identify 900150983cd24fb0d6963f7d28e17f72 | grep -q md5 || { echo "hash test: identify md5"; exit 1; }
"$H" --identify "$(printf 'a%.0s' $(seq 1 128))" | grep -q sha512 || { echo "hash test: identify sha512"; exit 1; }
rc=0; "$H" -a nothing -s x >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "hash test: a wrong kind must be 2"; exit 1; }
rc=0; "$H" /nonexistent/file >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "hash test: a missing file must be 1"; exit 1; }
rm -rf "$T"
echo "hash test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
