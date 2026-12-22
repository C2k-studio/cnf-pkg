#!/bin/sh
# afengine: the reader of mp4 boxes on a small file made here (a video track and a sound track, moov after mdat)
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
[ "$(./_out/afengine --version)" = "afengine $(cat VERSION)" ] || { echo "afengine test: --version differs from VERSION"; exit 1; }
./_out/afengine --words | head -1 | grep -q "^# afengine $(cat VERSION)$" || { echo "afengine test: --words: the first line is not # afengine VERSION"; exit 1; }
# afengine is a static program (starts in about 1 ms); the part that needs <native> is the helper afengine-audio
python3 - _out/afengine _out/afengine-audio <<'PY' || { echo "afengine test: afengine must be static and afengine-audio dynamic"; exit 1; }
import struct, sys
def dyn(p):
    d = open(p, 'rb').read(4096); phoff = struct.unpack_from('<Q', d, 32)[0]; phsz = struct.unpack_from('<H', d, 54)[0]; phn = struct.unpack_from('<H', d, 56)[0]
    return any(struct.unpack_from('<I', d, phoff + i * phsz)[0] == 3 for i in range(phn))
sys.exit(0 if (not dyn(sys.argv[1]) and dyn(sys.argv[2])) else 1)
PY
[ "$(./_out/afengine-audio --version | cut -d' ' -f1)" = "afengine-audio" ] || { echo "afengine test: afengine-audio --version"; exit 1; }
T0=$(mktemp -d); cp _out/afengine "$T0/afengine"; rc=0; out=$("$T0/afengine" play x.wav 2>&1) || rc=$?; rm -rf "$T0"
[ "$rc" = 1 ] && echo "$out" | grep -q "helper afengine-audio is not here" || { echo "afengine test: without the helper play says so ($rc: $out)"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
python3 - "$T/t.mp4" <<'PY'
import struct,sys
def box(t,p): return struct.pack('>I',8+len(p))+t+p
def full(t,v,f,p): return box(t,struct.pack('>I',(v<<24)|f)+p)
mvhd=full(b'mvhd',0,0,struct.pack('>IIII',0,0,1000,12500)+b'\0'*80)
tkhd=full(b'tkhd',0,3,struct.pack('>IIIII',0,0,1,0,12500)+b'\0'*(8+2+2+2+2+36)+struct.pack('>II',1280<<16,720<<16))
mdhd=full(b'mdhd',0,0,struct.pack('>IIII',0,0,30000,375000)+b'\0'*4)
hdlr=full(b'hdlr',0,0,b'\0\0\0\0vide'+b'\0'*12+b'v\0')
avcc=box(b'avcC',bytes([1,100,0,40])+b'\xff\xe1\0\0\x01\0\0')
entry=b'\0'*6+struct.pack('>H',1)+b'\0'*16+struct.pack('>HH',1280,720)+struct.pack('>IIIH',0x480000,0x480000,0,1)+b'\0'*32+struct.pack('>Hh',24,-1)+avcc
stsd=full(b'stsd',0,0,struct.pack('>I',1)+box(b'avc1',entry))
stsz=full(b'stsz',0,0,struct.pack('>II',0,375))
trakv=box(b'trak',tkhd+box(b'mdia',mdhd+hdlr+box(b'minf',box(b'stbl',stsd+stsz))))
hdlr2=full(b'hdlr',0,0,b'\0\0\0\0soun'+b'\0'*12+b'a\0')
mdhd2=full(b'mdhd',0,0,struct.pack('>IIII',0,0,44100,551250)+b'\0'*4)
ae=b'\0'*6+struct.pack('>H',1)+b'\0'*8+struct.pack('>HHHH',2,16,0,0)+struct.pack('>I',44100<<16)
traka=box(b'trak',box(b'mdia',mdhd2+hdlr2+box(b'minf',box(b'stbl',full(b'stsd',0,0,struct.pack('>I',1)+box(b'mp4a',ae))))))
moov=box(b'moov',mvhd+trakv+traka)
ftyp=box(b'ftyp',b'isom'+struct.pack('>I',512)+b'isomavc1')
open(sys.argv[1],'wb').write(ftyp+box(b'mdat',b'\0'*100)+moov)
PY
# play: only in cmf, and the file must be there
out=$(env -u CMF_API ./_out/afengine play "$T/t.mp4" 2>&1) && { echo "afengine test: play outside cmf"; exit 1; }
echo "$out" | grep "cmf" >/dev/null || { echo "afengine test: play outside: $out"; exit 1; }
out=$(CMF_API="$T/sock" ./_out/afengine play "$T/none.mp4" 2>&1) && { echo "afengine test: missing file"; exit 1; }
echo "$out" | grep "no such file" >/dev/null || { echo "afengine test: missing: $out"; exit 1; }
# a small app: what it is asked, and its answer
python3 - "$T/sock" "$T/asked" <<'PY' &
import socket,sys
s=socket.socket(socket.AF_UNIX); s.bind(sys.argv[1]); s.listen(4); s.settimeout(20)
f=open(sys.argv[2],'wb')
for i in range(2):
    c,_=s.accept(); d=b''
    while True:
        p=c.recv(4096)
        if not p: break
        d+=p
    f.write(d.replace(b'\0',b' ')+b'\n'); f.flush(); c.sendall(b'0'); c.close()
PY
APP=$!
i=0; while [ ! -S "$T/sock" ] && [ $i -lt 100 ]; do sleep 0.1; i=$((i+1)); done
(cd "$T" && CMF_API="$T/sock" "$OLDPWD/_out/afengine" play t.mp4) || { echo "afengine test: play"; exit 1; }
CMF_API="$T/sock" ./_out/afengine pause || { echo "afengine test: pause"; exit 1; }
wait $APP
grep -x "play .*/t.mp4" "$T/asked" >/dev/null || { echo "afengine test: asked: $(cat "$T/asked")"; exit 1; }
grep -x "pause" "$T/asked" >/dev/null || { echo "afengine test: pause was not asked"; exit 1; }
out=$(./_out/afengine info "$T/t.mp4")
echo "$out" | grep "brand isom" >/dev/null || { echo "afengine test: brand"; exit 1; }
echo "$out" | grep "length: 0:12.5" >/dev/null || { echo "afengine test: length"; exit 1; }
echo "$out" | grep "1280x720  High, level 4.0" >/dev/null || { echo "afengine test: video track"; exit 1; }
echo "$out" | grep "375 frames, 30.0 fps" >/dev/null || { echo "afengine test: frames"; exit 1; }
echo "$out" | grep "44100 Hz, 2 channels" >/dev/null || { echo "afengine test: audio track"; exit 1; }
printf 'not a video file at all' > "$T/x.bin"
if ./_out/afengine info "$T/x.bin" >/dev/null 2>&1; then echo "afengine test: a bad file must fail"; exit 1; fi
echo "afengine tests: ok"
sh test_flac.sh ./_out/afengine || exit 1
# a song in a window (the app is pretended by fake_app.py): the window opens, the buttons and the bar reach the app, STOP only stops (the window stays), q or the end ends the program
S=$(mktemp -d); trap 'rm -rf "$T" "$S"' EXIT; : > "$S/song.mp3"
out=$(python3 -I fake_app.py "$PWD/_out/afengine" "$S/song.mp3" "tap-pause tap-play tap-bar tap-forward tap-back tap-stop tap-play key-q") || { echo "afengine test: the song window"; exit 1; }
[ "$(echo "$out" | head -2 | tr '\n' '|')" = "open 480 180|play song.mp3|" ] || { echo "afengine test: the window opens and the song starts: $out"; exit 1; }
[ "$(echo "$out" | sed -n '3,5p' | tr '\n' '|')" = "pause|resume|seek 90000|" ] || { echo "afengine test: pause, play, the bar: $out"; exit 1; }
fwd=$(echo "$out" | sed -n '6p' | sed 's/seek //'); back=$(echo "$out" | sed -n '7p' | sed 's/seek //')        # the song goes on while the test runs: about 90000 + 10000, then 10000 less
[ "$fwd" -ge 100000 ] && [ "$fwd" -lt 106000 ] && [ "$back" -ge 90000 ] && [ "$back" -lt "$fwd" ] || { echo "afengine test: +10 s ($fwd) and -10 s ($back): $out"; exit 1; }
[ "$(echo "$out" | grep -c '^play song.mp3')" = 2 ] || { echo "afengine test: STOP only stops (the window stays) and PLAY plays again from the start: $out"; exit 1; }
echo "$out" | grep -q "^stop" && echo "$out" | grep -q "^gfx-close" && echo "$out" | grep -q "^EXIT 0" || { echo "afengine test: the key q closes the window and ends with 0: $out"; exit 1; }
out=$(python3 -I fake_app.py "$PWD/_out/afengine" "$S/song.mp3" "key-space key-space end") || { echo "afengine test: keys"; exit 1; }
echo "$out" | grep -q "^pause" && echo "$out" | grep -q "^resume" && echo "$out" | grep -q "^stop" && echo "$out" | grep -q "^EXIT 0" || { echo "afengine test: the space key pauses and plays, the end of the song ends: $out"; exit 1; }
