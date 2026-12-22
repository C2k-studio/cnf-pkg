#!/bin/sh
# test_flac.sh: the FLAC decoder of Jex against files made by make_flac.py (an encoder written from the FLAC format: constant, verbatim, fixed 0-4, LPC, Rice with both
# parameter sizes, wasted bits, the three stereo modes, 8 / 16 / 24 bits). The MD5 in each file is made by Python from the samples, so "MD5 ok" is a check from outside the decoder;
# the WAV that comes out is read by the wave module of Python and its samples are compared with the ones the encoder started from.
set -eu
cd "$(dirname "$0")"
D=${1:-./_out/afengine}
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
for k in stereo16 mono8 mono24 wasted; do
  python3 make_flac.py "$T/$k.flac" $k > /dev/null
  out=$("$D" decode "$T/$k.flac" "$T/$k.wav") || { echo "flac test ($k): the decoder failed: $out"; exit 1; }
  echo "$out" | grep -q "MD5 ok$" || { echo "flac test ($k): no MD5 ok: $out"; exit 1; }
  python3 - "$T/$k.wav" "$T/$k.flac.pcm" "$k" <<'PY' || { echo "flac test ($k): the WAV differs from the samples"; exit 1; }
import sys, wave
w = wave.open(sys.argv[1]); data = w.readframes(w.getnframes()); pcm = open(sys.argv[2], 'rb').read()
if sys.argv[3] == 'mono8': pcm = bytes((b + 128) & 255 for b in pcm)       # WAV 8 bit is unsigned, FLAC signed
sys.exit(0 if data == pcm else 1)
PY
done
# a changed byte inside a frame: the CRC says so, nothing is written
python3 - "$T/stereo16.flac" "$T/bad.flac" <<'PY'
import sys
d = bytearray(open(sys.argv[1], 'rb').read()); d[len(d) // 2] ^= 0x10; open(sys.argv[2], 'wb').write(d)
PY
rc=0; "$D" decode "$T/bad.flac" "$T/bad.wav" > /dev/null 2> "$T/bad.err" || rc=$?
[ "$rc" = 1 ] && grep -Eq "CRC|bad subframe|bad header" "$T/bad.err" && [ ! -e "$T/bad.wav" ] || { echo "flac test: a damaged file must fail with a message and write nothing: rc $rc $(cat "$T/bad.err")"; exit 1; }
# cut in the middle of a frame; not a FLAC file
head -c 3000 "$T/stereo16.flac" > "$T/cut.flac"
rc=0; "$D" decode "$T/cut.flac" "$T/cut.wav" > /dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "flac test: a cut file must fail, rc $rc"; exit 1; }
printf 'this is not flac, it is a text of some length so that the size check passes' > "$T/x.flac"
rc=0; "$D" decode "$T/x.flac" "$T/x.wav" > /dev/null 2> "$T/x.err" || rc=$?
[ "$rc" = 1 ] && grep -q "not a FLAC file" "$T/x.err" || { echo "flac test: not a FLAC file: rc $rc"; exit 1; }
# the MD5 of the file is wrong: the decoder says so
python3 - "$T/stereo16.flac" "$T/md5.flac" <<'PY'
import sys
d = bytearray(open(sys.argv[1], 'rb').read()); d[8 + 18] ^= 0x01; open(sys.argv[2], 'wb').write(d)   # a bit of the MD5 in STREAMINFO
PY
rc=0; "$D" decode "$T/md5.flac" "$T/md5.wav" > /dev/null 2> "$T/md5.err" || rc=$?
[ "$rc" = 1 ] && grep -q "do not match the MD5" "$T/md5.err" || { echo "flac test: a wrong MD5 must be told: rc $rc $(cat "$T/md5.err")"; exit 1; }
echo "flac test: ok"
