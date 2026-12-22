#!/bin/sh
# qrcode: makes codes and reads them back; the dots are compared with the python module qrcode (when python3 has it) for every level and several sizes
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
Q=./_out/qrcode
[ "$($Q --version)" = "qrcode $(cat VERSION)" ] || { echo "qrcode test: --version differs from VERSION"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
for text in "1" "12345678" "HELLO WORLD" "https://example.org/a?b=c" "hello สวัสดี" "x"; do
    for lv in L M Q H; do
        $Q "$text" -l $lv -o "$T/a.png" > /dev/null || { echo "qrcode test: make $text $lv"; exit 1; }
        [ "$($Q -r "$T/a.png")" = "$text" ] || { echo "qrcode test: round trip of '$text' at $lv"; exit 1; }
    done
done
# a long text (a big version) and the input from a pipe
long=$(python3 -c "print('Jex ' * 300)")
printf '%s' "$long" | $Q - -l L -s 3 -o "$T/b.png" > /dev/null || { echo "qrcode test: long text"; exit 1; }
[ "$($Q -r "$T/b.png")" = "$(printf '%s' "$long")" ] || { echo "qrcode test: long text back"; exit 1; }
# the terminal form has lines of half blocks
$Q "abc" | grep -q "▀" || { echo "qrcode test: terminal form"; exit 1; }
# a text that is too long, a bad option
if $Q "$(python3 -c "print('x' * 3000)")" > /dev/null 2>&1; then echo "qrcode test: a text too long must fail"; exit 1; fi
if $Q -l Z x > /dev/null 2>&1; then echo "qrcode test: a bad level must fail"; exit 1; fi
# the standard: the same dots as the python module for each level and size, with the mask that we chose
if python3 -c "import qrcode" 2>/dev/null; then
    python3 -I - "$Q" <<'PY' || { echo "qrcode test: the dots differ from the python module"; exit 1; }
import subprocess, sys, tempfile, os
import qrcode
from qrcode.constants import ERROR_CORRECT_L, ERROR_CORRECT_M, ERROR_CORRECT_Q, ERROR_CORRECT_H
from PIL import Image
lv = [ERROR_CORRECT_L, ERROR_CORRECT_M, ERROR_CORRECT_Q, ERROR_CORRECT_H]
names = "LMQH"
bad = 0; n = 0
d = tempfile.mkdtemp()
for t in ["1", "12345678", "HELLO WORLD", "https://example.org/a?b=c", "hello", "0123456789" * 4, "A" * 100, "x" * 400, "Jex language " * 60, "7" * 500]:
    for l in range(4):
        p = os.path.join(d, "a.png")
        subprocess.run([sys.argv[1], t, "-l", names[l], "-s", "1", "-o", p], check=True, capture_output=True)
        im = Image.open(p).convert("L")
        size = im.size[0] - 8                      # the quiet zone of 4 dots on each side
        mods = [[1 if im.getpixel((x + 4, y + 4)) < 128 else 0 for x in range(size)] for y in range(size)]
        ver = (size - 17) // 4
        # the module of python takes the mask by itself; try the 8 masks and see if one gives our dots
        found = False
        for mask in range(8):
            q = qrcode.QRCode(version=ver, error_correction=lv[l], mask_pattern=mask, border=0)
            q.add_data(t); q.make(fit=False)
            if [[1 if c else 0 for c in r] for r in q.modules] == mods: found = True; break
        n += 1
        if not found: bad += 1; print("different:", t[:10], names[l], "version", ver)
print(n, "compared,", bad, "different")
sys.exit(1 if bad else 0)
PY
fi
# an unknown long option exits 2 and is not made into a code (CLI-STANDARD section 3); after -- the word is text
rc=0; got=$($Q --no-such-option-xyz 2>&1) || rc=$?
[ "$rc" = 2 ] || { echo "qrcode test: an unknown option must exit 2 (got $rc)"; exit 1; }
case "$got" in *'unknown option "--no-such-option-xyz"'*) ;; *) echo "qrcode test: the message of an unknown option: $got"; exit 1 ;; esac
rc=0; $Q -- --not-an-option > /dev/null 2>&1 || rc=$?
[ "$rc" = 0 ] || { echo "qrcode test: text after -- must be made into a code (got $rc)"; exit 1; }
echo "qrcode test: ok"
