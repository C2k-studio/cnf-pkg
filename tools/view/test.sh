#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
P="$PWD/_out/view"
[ "$("$P" --version)" = "view $(cat VERSION)" ] || { echo "view test: --version differs from VERSION"; exit 1; }
"$P" --help >/dev/null || { echo "view test: --help"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
want() { [ "$2" = "$3" ] || { echo "view test: $1"; echo "--- wanted"; echo "$2"; echo "--- got"; echo "$3"; exit 1; }; }
printf 'hello\nworld\n' > "$T/a.txt"
printf 'a\000b\377\n' > "$T/b.dat"
mkdir "$T/d"; echo x > "$T/d/f.txt"; mkdir "$T/d/sub"
want "a text is printed (no terminal)" "hello
world" "$("$P" "$T/a.txt")"
want "the kind of a text" "$T/a.txt: text" "$("$P" -k "$T/a.txt")"
want "the kind of a binary file" "$T/b.dat: binary" "$("$P" -k "$T/b.dat")"
want "the kind of a folder" "$T/d: folder" "$("$P" -k "$T/d")"
want "the bytes" "00000000  61 00 62 ff 0a                                    |a.b..|" "$("$P" -x "$T/b.dat")"
want "a binary file shows its bytes" "00000000  61 00 62 ff 0a                                    |a.b..|" "$("$P" "$T/b.dat")"
case "$("$P" "$T/d")" in *"f.txt"*"sub/"*|*"sub/"*"f.txt"*) ;; *) echo "view test: a folder lists its names"; exit 1;; esac
printf '\211PNG\r\n\032\n' > "$T/pic"
want "a picture is known by its first bytes" "$T/pic: picture" "$("$P" -k "$T/pic")"
"$P" "$T/pic" >/dev/null 2>&1 && { echo "view test: a picture without a terminal must fail"; exit 1; }
"$P" "$T/none" >/dev/null 2>&1 && { echo "view test: a missing file must fail"; exit 1; }
"$P" >/dev/null 2>&1 && { echo "view test: no file must fail"; exit 1; }
"$P" -z "$T/a.txt" >/dev/null 2>&1 && { echo "view test: an unknown option must fail"; exit 1; }
for e in jpg gif pdf mp4 mp3; do : > "$T/x.$e"; done
want "by the name: jpg" "$T/x.jpg: picture" "$("$P" -k "$T/x.jpg")"
want "by the name: pdf" "$T/x.pdf: pdf" "$("$P" -k "$T/x.pdf")"
want "by the name: mp4" "$T/x.mp4: video" "$("$P" -k "$T/x.mp4")"
want "by the name: mp3" "$T/x.mp3: audio" "$("$P" -k "$T/x.mp3")"
# the picture goes to the tool image (a small program that says what it was given), on a terminal
mkdir "$T/bin"; printf '#!/bin/sh\necho "image got: $*" > "%s/got"\n' "$T" > "$T/bin/image"; chmod +x "$T/bin/image"
PATH="$T/bin:$PATH" python3 view_test.py "$P" "$T" "$T/pic" || { echo "view test: the picture goes to image (view_test.py)"; exit 1; }
echo "view test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
