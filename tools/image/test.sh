#!/bin/sh
# image: the pictures in a window (a pretend cmf), JPEG and PNG are read as another decoder (Pillow) reads them, the background of a photo goes, the sizes and the pieces are right
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null; ROOT=$PWD
CLI_DIR="$PWD"
[ "$(./_out/image --version)" = "image $(cat VERSION)" ] || { echo "image test: --version differs from VERSION"; exit 1; }
./_out/image --words | head -1 | grep -q "^# image $(cat VERSION)$" || { echo "image test: --words: the first line is not # image VERSION"; exit 1; }
./_out/image --help > /dev/null || { echo "image test: --help"; exit 1; }
I="$PWD/_out/image"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cd "$T"
python3 -I - <<'PY' || { echo "image test: Pillow is needed to make the test pictures"; exit 1; }
from PIL import Image, ImageDraw, ImageFilter
im = Image.new('RGB', (53, 37), (200, 30, 30))                       # not a multiple of 8, on purpose
d = ImageDraw.Draw(im)
d.rectangle((5, 5, 30, 20), fill=(30, 200, 30)); d.ellipse((20, 10, 48, 34), fill=(30, 30, 220)); d.line((0, 0, 52, 36), fill=(250, 250, 0), width=2)
im.save('j444.jpg', quality=95, subsampling=0)
im.save('j420.jpg', quality=95, subsampling=2)
im.convert('L').save('jgrey.jpg', quality=95)
im.save('jprog.jpg', quality=90, progressive=True)
for n in ('j444', 'j420', 'jgrey'):
    Image.open(n + '.jpg').convert('RGB').save(n + '_ref.png')
# a "photo": a rocket (a polygon) on a sky with a gradient and noise, as JPEG
import random
random.seed(5)
W, H = 300, 600
sky = Image.new('RGB', (W, H))
px = sky.load()
for y in range(H):
    for x in range(W):
        px[x, y] = (110 + y // 40, 150 + y // 50, 205 - y // 60)
sky = sky.filter(ImageFilter.GaussianBlur(2))
mask = Image.new('L', (W, H), 0)
md = ImageDraw.Draw(mask)
md.polygon([(150, 40), (185, 140), (185, 520), (115, 520), (115, 140)], fill=255)
rocket = Image.new('RGB', (W, H), (235, 235, 238))
rd = ImageDraw.Draw(rocket)
rd.rectangle((115, 300, 185, 360), fill=(30, 30, 30)); rd.rectangle((115, 450, 185, 520), fill=(160, 60, 40))
sky.paste(rocket, (0, 0), mask)
sky.save('photo.jpg', quality=92, subsampling=2)
mask.save('mask_ref.png')
Image.new('RGB', (40, 40), (128, 128, 128)).save('flat.png')
PY
for n in j444 j420 jgrey; do
    "$I" convert $n.jpg $n.png > /dev/null || { echo "image test: convert $n"; exit 1; }
    python3 -I -c "
from PIL import Image, ImageChops
a=Image.open('$n.png').convert('RGB'); b=Image.open('${n}_ref.png').convert('RGB')
assert a.size==b.size, (a.size,b.size)
diff=ImageChops.difference(a,b); m=max(diff.getextrema(),key=lambda e:e[1])[1]
assert m<=4, ('$n', 'largest difference', m)" || { echo "image test: $n differs from Pillow"; exit 1; }
done
if "$I" convert jprog.jpg p.png > /dev/null 2> err.txt; then echo "image test: a progressive JPEG must be refused"; exit 1; fi
grep -q progressive err.txt || { echo "image test: the message about a progressive JPEG"; exit 1; }
printf 'not a picture' > bad.bin
if "$I" info bad.bin > /dev/null 2>&1; then echo "image test: a file that is no picture must fail"; exit 1; fi
"$I" info photo.jpg | grep -q "300 x 600" || { echo "image test: info"; exit 1; }
"$I" cut photo.jpg cut.png --tol 30 > /dev/null || { echo "image test: cut"; exit 1; }
python3 -I -c "
from PIL import Image
c=Image.open('cut.png').convert('RGBA'); m=Image.open('mask_ref.png').convert('L')
# the rocket is 70 wide and 480 high in the picture: the cut is trimmed to it
bb=m.getbbox(); assert abs(c.width-(bb[2]-bb[0]))<=3 and abs(c.height-(bb[3]-bb[1]))<=3, (c.size, bb)
m=m.crop((bb[0]-0,bb[1]-0,bb[2],bb[3])).resize(c.size)
bad=0; tot=0
for y in range(c.height):
    for x in range(c.width):
        inside=m.getpixel((x,y))>127
        if inside or c.getpixel((x,y))[3]>0:
            tot+=1
            if inside!=(c.getpixel((x,y))[3]>127): bad+=1
assert bad*100<tot*8, ('mask differs', bad, tot)
assert c.getpixel((0,0))[3]==0" || { echo "image test: the cut picture differs from the rocket"; exit 1; }
"$I" meter cut.png meter.png --height-m 50 --ppm 4 > /dev/null || { echo "image test: meter"; exit 1; }
python3 -I -c "
from PIL import Image
m=Image.open('meter.png'); assert m.height==200, m.size" || { echo "image test: meter height"; exit 1; }
"$I" scale cut.png s.png --width 35 > /dev/null || { echo "image test: scale"; exit 1; }
python3 -I -c "
from PIL import Image
s=Image.open('s.png'); assert s.width==35, s.size" || { echo "image test: scale width"; exit 1; }
"$I" slice cut.png part --at 0.25,0.5 > /dev/null || { echo "image test: slice"; exit 1; }
python3 -I -c "
from PIL import Image
c=Image.open('cut.png'); a=Image.open('part_1.png'); b=Image.open('part_2.png'); d=Image.open('part_3.png')
assert a.height+b.height+d.height==c.height, (a.size,b.size,d.size,c.size)
assert abs(a.height-c.height*0.25)<=1" || { echo "image test: slice heights"; exit 1; }
"$I" normal flat.png n.png > /dev/null || { echo "image test: normal"; exit 1; }
python3 -I -c "
from PIL import Image
p=Image.open('n.png').convert('RGB').getpixel((20,20)); assert p==(128,128,255), p" || { echo "image test: a flat picture has the normal (128,128,255)"; exit 1; }
"$I" credit data/art/x.png --source "Example" --license CC0 --file CREDITS.md > /dev/null || { echo "image test: credit"; exit 1; }
grep -q 'x.png.*Example.*CC0' CREDITS.md || { echo "image test: the line of credit"; exit 1; }
# a QR code in a picture (JPEG and PNG), and a picture without one
python3 -I - <<'PY' || { echo "image test: Python needs the qrcode module for the test of scan (pip install qrcode)"; exit 1; }
import qrcode
from PIL import Image
q = qrcode.QRCode(box_size=6, border=4); q.add_data('otpauth://totp/Test:me?secret=JBSWY3DPEHPK3PXP&issuer=Test'); q.make(fit=True)
im = q.make_image(fill_color='black', back_color='white').convert('RGB')
im.save('qr.png'); im.save('qr.jpg', quality=80, subsampling=2); im.rotate(20, expand=True, fillcolor=(255, 255, 255)).save('qr_rot.jpg', quality=75)
PY
for f in qr.png qr.jpg qr_rot.jpg; do
    [ "$("$I" scan $f)" = "otpauth://totp/Test:me?secret=JBSWY3DPEHPK3PXP&issuer=Test" ] || { echo "image test: scan $f"; exit 1; }
done
if "$I" scan flat.png > /dev/null 2>&1; then echo "image test: a picture without a code must fail"; exit 1; fi
# ---- the pictures in a window: a pretend cmf (fake_app.py) takes them
VI="$I"; F="$ROOT/fake_app.py"
V2=$(mktemp -d); trap 'rm -rf "$T" "$V2"' EXIT
mkdir -p "$V2/pics" "$V2/none" "$V2/w"
python3 -I - "$V2" <<'PY' || { echo "image test: Python needs Pillow"; exit 1; }
import sys
from PIL import Image
t = sys.argv[1]
Image.new('RGB', (40, 20), (200, 100, 50)).save(t + '/pics/a.png')
Image.new('RGB', (30, 30), (0, 0, 255)).save(t + '/pics/b.jpg', quality=100)
Image.new('RGBA', (10, 12), (0, 255, 0, 128)).save(t + '/pics/c.PNG', format='PNG')
Image.new('RGB', (4000, 2000), (9, 9, 9)).save(t + '/big.png')
open(t + '/pics/notes.txt', 'w').write('x')
open(t + '/BAD-broken.png', 'wb').write(b'\x89PNG nonsense')
PY
fail() { echo "image test: $1"; echo "$out"; exit 1; }
rc=0; out=$(env -u CMF "$VI" "$V2/pics/a.png" 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q cmf || fail "outside cmf"
rc=0; out=$(python3 -I "$F" "$VI" "$V2/w" one "$V2/nothing.png" 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q "no such" || fail "a file that is not there"
rc=0; out=$(python3 -I "$F" "$VI" "$V2/w" one "$V2/none" 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q "no pictures" || fail "a folder without pictures"
rc=0; out=$(python3 -I "$F" "$VI" "$V2/w" one "$V2/BAD-broken.png" 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q "cannot read it" || fail "a broken picture (the app says so)"
# one file: shown, blue-green-red order, q ends, nothing left behind
out=$(python3 -I "$F" "$VI" "$V2/w" one view "$V2/pics/a.png") || fail "one picture (the word view)"
echo "$out" | grep -qx "open 40 20" || fail "the size"
echo "$out" | grep -qx "present 1 50,100,200,255" || fail "the dots (blue, green, red, alpha)"
echo "$out" | grep -qx "close" || fail "q closes the window"
echo "$out" | grep -qx "LEFT 0" || fail "the file of the dots stays behind"
# walk: n and the right arrow go on, p and a touch on the left go back, a touch on the right goes on
out=$(python3 -I "$F" "$VI" "$V2/w" walk "$V2/pics/a.png") || fail "walking"
got=$(echo "$out" | grep '^open' | tr '\n' ';')
[ "$got" = "open 40 20;open 30 30;open 10 12;open 30 30;open 40 20;open 30 30;" ] || fail "the order: $got"
echo "$out" | grep -q "present 1 0,255,0,128" || fail "see-through dots"
# the folder; the cross of the window ends; Esc ends
out=$(python3 -I "$F" "$VI" "$V2/w" cross "$V2/pics") || fail "a folder, the cross"
echo "$out" | grep -qx "open 40 20" && echo "$out" | grep -qx "LEFT 0" || fail "the folder"
out=$(python3 -I "$F" "$VI" "$V2/w" esc "$V2/pics/b.jpg") || fail "Esc"
echo "$out" | grep -qx "open 30 30" && echo "$out" | grep -qx close || fail "a JPEG, Esc"
# a large picture is made smaller to fit the window of the app (1920 x 1080)
out=$(python3 -I "$F" "$VI" "$V2/w" one "$V2/big.png") || fail "a large picture"
echo "$out" | grep -qx "open 1333 666" || fail "the size of a large picture"
echo "$out" | grep -qx "present 1 9,9,9,255" || fail "its dots"
out=$(python3 -I "$F" "$VI" "$V2/w" one "$V2/pics/a.png") || fail "one picture (no word)"
echo "$out" | grep -qx "open 40 20" || fail "image FILE looks at it"
# ---- pages of a PDF and kinds of pictures that the app decodes (the tool has no decoder for them)
mkdir -p "$V2/d" "$V2/e"
printf 'pretend pdf' > "$V2/d/a.pdf"; printf 'pretend gif' > "$V2/d/b.gif"
out=$(python3 -I "$F" "$VI" "$V2/w" pdf "$V2/d/a.pdf") || fail "a PDF"
got=$(echo "$out" | grep '^open\|^present\|^decode' | tr '\n' ';')
[ "$got" = "decode a.pdf 0;open 20 10;present 1 1,0,0,255;decode a.pdf 1;open 20 10;present 1 2,0,0,255;decode a.pdf 2;open 20 10;present 1 3,0,0,255;decode b.gif 0;open 12 8;present 1 7,8,9,255;decode a.pdf 100000;open 20 10;present 1 3,0,0,255;" ] || fail "the pages: $got"
# a progressive JPEG (the tool does not read it) goes to the app; a file the app cannot read is passed over, and alone it is an error
python3 -I - "$V2" <<'PY'
import sys
from PIL import Image
Image.new('RGB', (30, 20), (1, 2, 3)).save(sys.argv[1] + '/e/prog.jpg', quality=90, progressive=True)
PY
out=$(python3 -I "$F" "$VI" "$V2/w" one "$V2/e/prog.jpg") || fail "a progressive JPEG"
echo "$out" | grep -qx "decode prog.jpg 0" && echo "$out" | grep -qx "present 1 7,8,9,255" || fail "the app reads what the tool cannot"
printf 'x' > "$V2/e/BAD.gif"
rc=0; out=$(python3 -I "$F" "$VI" "$V2/w" one "$V2/e/BAD.gif" 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q "cannot read it" || fail "a file that the app cannot read"
echo "image tests passed"
sh "$CLI_DIR/test_cli.sh" || exit 1
