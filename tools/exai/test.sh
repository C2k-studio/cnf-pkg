#!/bin/sh
# builds exai and checks it; the parts that need an NPU are passed over on a machine without one
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
X="$PWD/_out/exai"; export EXAI_MODEL="$PWD/model/yunet.exm"; unset EXSHELL_API || true
[ "$("$X" --version)" = "exai $(cat VERSION)" ] || { echo "exai test: --version differs from VERSION"; exit 1; }
"$X" --help | grep -q "exai faces PHOTO" || { echo "exai test: help"; exit 1; }
if "$X" --help | awk 'length > 40 { bad = 1 } END { exit !bad }'; then echo "exai test: the help is wider than 40"; exit 1; fi
[ "$(sha256sum "$EXAI_MODEL" | cut -d' ' -f1)" = "$(sed -n 's/^String model_sum() { return "\(.*\)"; }/\1/p' exai.jex)" ] || { echo "exai test: the checksum of the model in exai.jex"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
printf 'not a picture' > "$T/x.jpg"; printf 'EXM1junk' > "$T/bad.exm"
no() { want=$1; shift; rc=0; out=$("$X" "$@" 2>&1) || rc=$?; [ $rc -ne 0 ] || { echo "exai test: exai $* must fail"; exit 1; }; case "$out" in *panic*|*segm*|*exception*) echo "exai test: $*: $out"; exit 1 ;; esac; case "$out" in *"$want"*) ;; *) echo "exai test: $*: wanted '$want', got: $out"; exit 1 ;; esac; }
no "unknown command" dance
no "which picture" faces
no "no such file" faces "$T/none.jpg"
no "not a JPG or PNG" faces "$T/x.jpg"
no "needs a value" faces test/face.jpg -o
no "160, 320 or 640" faces test/face.jpg -s 333
no "from 0.1 to 0.99" faces test/face.jpg --min 7
no "takes no picture" scan test/face.jpg
no "needs seconds" scan --timeout x
no "terminal of the app" scan < /dev/null
EXAI_MODEL="$T/bad.exm" no "not a model" faces test/face.jpg
if "$X" info | grep -q "NPU: yes"; then
    "$X" check test/ref_in.bin test/ref_out.bin >/dev/null || { echo "exai test: the numbers of the NPU differ from the reference"; exit 1; }
    "$X" faces test/face.jpg -o "$T/out.png" > "$T/r.txt" || { echo "exai test: faces"; cat "$T/r.txt"; exit 1; }
    grep -q "^1 face " "$T/r.txt" || { echo "exai test: one face is in the picture"; cat "$T/r.txt"; exit 1; }
    awk '/^  x /{ x=$2; y=$4; w=$5; h=$7; if (x<75||x>105||y<22||y>52||w<35||w>58||h<42||h>66) exit 1 }' "$T/r.txt" || { echo "exai test: the box of the face"; cat "$T/r.txt"; exit 1; }
    python3 -I -c "import sys; from PIL import Image; a=Image.open(sys.argv[1]).convert('RGB'); assert a.size==(256,256) and any(p==(0,255,80) for p in a.getdata())" "$T/out.png" || { echo "exai test: the drawn picture"; exit 1; }
    "$X" faces test/empty.png | grep -q "^0 faces " || { echo "exai test: no face in an empty picture"; exit 1; }
    # a picture that the camera saved lying, with the note how to turn it: the same boxes as upright
    python3 -I - "$T" <<'PY'
import sys
from PIL import Image
t = sys.argv[1]
im = Image.open('test/face.jpg').convert('RGB')
im.save(t + '/face.jpg', quality=90)
Image.new('RGB', (640, 480), (80, 90, 100)).save(t + '/empty.jpg')
for turn, rot in ((6, Image.ROTATE_90), (8, Image.ROTATE_270), (3, Image.ROTATE_180)):
    e = Image.Exif(); e[274] = turn
    wide = Image.new('RGB', (320, 256), (20, 20, 20)); wide.paste(im, (0, 0))
    wide.transpose(rot).save(t + '/turn%d.jpg' % turn, quality=90, exif=e.tobytes())
    if turn == 6: wide.transpose(rot).save(t + '/turned.jpg', quality=90, exif=e.tobytes())
open(t + '/broken.jpg', 'wb').write(b'\xff\xd8 not a picture')
PY
    for turn in 3 6 8; do
        "$X" faces "$T/turn$turn.jpg" -o "$T/t.png" > "$T/r.txt" || { echo "exai test: turned $turn"; cat "$T/r.txt"; exit 1; }
        grep -q "^1 face " "$T/r.txt" && awk '/^  x /{ x=$2; y=$4; w=$5; h=$7; if (x<75||x>105||y<22||y>52||w<35||w>58||h<42||h>66) exit 1 }' "$T/r.txt" || { echo "exai test: a picture turned $turn"; cat "$T/r.txt"; exit 1; }
        python3 -I -c "import sys; from PIL import Image; assert Image.open(sys.argv[1]).size == (320, 256)" "$T/t.png" || { echo "exai test: the drawn picture is upright ($turn)"; exit 1; }
    done
    # in the app: the app talks to the NPU, exai asks it through the socket
    python3 -I fake_api.py "$T/api.sock" "$T/api.log" face > "$T/api.ready" & API=$!; sleep 0.7
    out=$(EXSHELL_API="$T/api.sock" "$X" info 2>&1) && echo "$out" | grep -q "NPU: yes (through the app)" || { echo "exai test: info through the app: $out"; kill $API; exit 1; }
    out=$(EXSHELL_API="$T/api.sock" "$X" faces "$T/face.jpg" -o "$T/app.png" 2>&1) && echo "$out" | grep -q "^1 face " && echo "$out" | grep -q "x 90  y 36  45 x 53  94%" && [ -s "$T/app.png" ] || { echo "exai test: faces through the app: $out"; kill $API; exit 1; }
    grep -q "^npu | faces | $T/face.jpg | $EXAI_MODEL | 320 | 70" "$T/api.log" || { echo "exai test: the words to the app"; cat "$T/api.log"; kill $API; exit 1; }
    out=$(EXSHELL_API="$T/api.sock" python3 -I fake_app.py face "$X" "$T" scan --once 2>&1) && echo "$out" | grep -q "1 face " && grep -q "^boxes;351,140,175,207$" "$T/said.txt" || { echo "exai test: scan through the app: $out"; cat "$T/said.txt"; kill $API; exit 1; }
    kill $API 2>/dev/null; wait $API 2>/dev/null || true
    for mode in old broken; do
        python3 -I fake_api.py "$T/api.sock" "$T/api.log" $mode > "$T/api.ready" & API=$!; sleep 0.7
        rc=0; out=$(EXSHELL_API="$T/api.sock" "$X" faces "$T/face.jpg" 2>&1) || rc=$?
        kill $API 2>/dev/null; wait $API 2>/dev/null || true
        case "$mode:$rc:$out" in old:1:*"too old for the NPU"*) ;; broken:1:*"did not answer"*) ;; *) echo "exai test: app $mode: $rc $out"; exit 1 ;; esac
    done
    # scan: the pretend app
    out=$(python3 -I fake_app.py face "$X" "$T" scan --once --keep "$T/kept.jpg" 2>&1) || { echo "exai test: scan: $out"; exit 1; }
    echo "$out" | grep -q "1 face " && cmp -s "$T/kept.jpg" "$T/face.jpg" || { echo "exai test: scan --once: $out"; exit 1; }
    grep -q "^boxes;[0-9]*,[0-9]*,[0-9]*,[0-9]*$" "$T/said.txt" && grep -q "^open;front;" "$T/said.txt" && grep -q "^toast;1 face" "$T/said.txt" && tail -1 "$T/said.txt" | grep -q "^close$" || { echo "exai test: what scan told the app"; cat "$T/said.txt"; exit 1; }
    [ ! -f "$T/exai-frame.jpg" ] || { echo "exai test: the frame is removed"; exit 1; }
    out=$(python3 -I fake_app.py turned "$X" "$T" scan --once --back 2>&1) || { echo "exai test: scan of a turned frame: $out"; exit 1; }
    grep -q "^open;back;" "$T/said.txt" || { echo "exai test: --back"; exit 1; }
    out=$(python3 -I fake_app.py quit "$X" "$T" scan 2>&1) || { echo "exai test: scan and q: $out"; exit 1; }
    echo "$out" | grep -q "most faces seen: 1" || { echo "exai test: scan and q: $out"; exit 1; }
    echo "$out" | grep -q "^pictures searched: [1-9][0-9]* (256x256, [0-9]* ms each)" || { echo "exai test: the report: $out"; exit 1; }
    rc=0; out=$(python3 -I fake_app.py broken "$X" "$T" scan --timeout 8 2>&1) || rc=$?; [ $rc -eq 1 ] && echo "$out" | grep -q "^pictures searched: 0" && echo "$out" | grep -q "^unreadable: [1-9]" && grep -q "^toast;no picture to search yet" "$T/said.txt" || { echo "exai test: unreadable pictures: $rc $out"; exit 1; }
    rc=0; out=$(python3 -I fake_app.py nobody "$X" "$T" scan --timeout 4 2>&1) || rc=$?; [ $rc -eq 1 ] && echo "$out" | grep -q "most faces seen: 0" || { echo "exai test: nobody: $rc $out"; exit 1; }
    rc=0; out=$(python3 -I fake_app.py refused "$X" "$T" scan 2>&1) || rc=$?; [ $rc -eq 1 ] && echo "$out" | grep -q "not allowed" || { echo "exai test: refused: $rc $out"; exit 1; }
else
    echo "exai test: no NPU here, the detection was not tried"
fi
# ---- exai look: the colours and the light of a picture (no network, no NPU: plain code)
python3 -I - "$T" <<'PY' || { echo "exai test: Pillow is needed for the pictures of look"; exit 1; }
import sys
from PIL import Image, ImageDraw
t = sys.argv[1]
Image.new('RGB', (64, 64), (220, 20, 20)).save(t + '/red.png')
Image.new('RGB', (64, 64), (5, 5, 5)).save(t + '/black.png')
Image.new('RGB', (64, 64), (250, 250, 250)).save(t + '/white.png')
im = Image.new('RGB', (64, 64), (20, 200, 40)); ImageDraw.Draw(im).rectangle([32, 0, 63, 63], fill=(30, 60, 220)); im.save(t + '/gb.png')
im = Image.new('RGB', (100, 100), (240, 240, 240)); ImageDraw.Draw(im).rectangle([25, 25, 74, 74], fill=(30, 30, 30)); im.save(t + '/backlit.png')
Image.new('RGB', (64, 64), (120, 120, 120)).save(t + '/grey.jpg', quality=95)
PY
out=$("$X" look "$T/red.png") || { echo "exai test: look red"; exit 1; }
echo "$out" | grep -q "^light: normal" && echo "$out" | grep -q "red *100%" || { echo "exai test: look red: $out"; exit 1; }
out=$("$X" look "$T/black.png"); echo "$out" | grep -q "^light: dark" && echo "$out" | grep -q "black *100%" || { echo "exai test: look black: $out"; exit 1; }
out=$("$X" look "$T/white.png"); echo "$out" | grep -q "^light: bright" && echo "$out" | grep -q "white *100%" && echo "$out" | grep -q "100% blown out" || { echo "exai test: look white: $out"; exit 1; }
out=$("$X" look "$T/gb.png"); echo "$out" | grep -q "green *50%" && echo "$out" | grep -q "blue *50%" || { echo "exai test: look green and blue: $out"; exit 1; }
out=$("$X" look "$T/backlit.png"); echo "$out" | grep -q "^light: backlit" || { echo "exai test: look backlit: $out"; exit 1; }
out=$("$X" look "$T/grey.jpg"); echo "$out" | grep -q "grey *100%" || { echo "exai test: look grey (a JPEG): $out"; exit 1; }
"$X" look "$T/gb.png" --json | python3 -I -c "
import json,sys
d=json.load(sys.stdin)
assert d['light'] in ('dark','normal','bright','backlit') and 0 <= d['mean'] <= 255, d
names={c['name']:c['percent'] for c in d['colours']}
assert names.get('green') == 50 and names.get('blue') == 50, names
" || { echo "exai test: look --json"; exit 1; }
if "$X" look "$T/x.jpg" > /dev/null 2>&1; then echo "exai test: look of a file that is no picture must fail"; exit 1; fi
if "$X" look > /dev/null 2>&1; then echo "exai test: look without a picture must fail"; exit 1; fi
"$X" --help | grep -q "exai look PHOTO" || { echo "exai test: help has look"; exit 1; }
echo "exai test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
