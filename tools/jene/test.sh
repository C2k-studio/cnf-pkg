#!/bin/sh
# jene: --version, help lines of at most 38 characters, jene -c makes the folder, the project file and the program
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
CLI_DIR="$PWD"
"$PWD/_out/jene" --help 2>&1 | grep -q "Examples" || { echo "jene test: --help has examples"; exit 1; }
[ "$(./_out/jene --version)" = "jene $(cat VERSION)" ] || { echo "jene test: --version differs from VERSION"; exit 1; }
# --words: the words of the tool (docs/CLI-STANDARD.md section 11): the first line names the tool and its version, and there is a line for the tool
./_out/jene --words | head -1 | grep -q "^# jene $(cat VERSION)$" || { echo "jene test: --words: the first line"; exit 1; }
./_out/jene --words | grep -q "^cmd   " || { echo "jene test: --words: no cmd line"; exit 1; }
long=$(./_out/jene --help | awk 'length($0) > 38' | wc -l)
[ "$long" = 0 ] || { echo "jene test: a line of --help is longer than 38 characters"; exit 1; }
J="$PWD/_out/jene"
JP="$PWD/../jpty/_out/jpty"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cd "$T"
"$J" -c demo >/dev/null
[ -f demo/demo.jene ] || { echo "jene test: no demo/demo.jene"; exit 1; }
[ -f demo/src/main.jex ] || { echo "jene test: the program must be src/main.jex"; exit 1; }
grep -q 'src/main.jex' demo/demo.jene || { echo "jene test: the project file must name src/main.jex"; exit 1; }
[ -d demo/src ] || { echo "jene test: no demo/src"; exit 1; }
"$J" nothing >/dev/null 2>&1 && { echo "jene test: a wrong option must fail"; exit 1; }
# jene setup NAME [-term|-2d|-pro]: a whole project with every folder; the modes differ in the starter; -3d is refused until the engine has 3D
"$J" setup t1 >/dev/null; [ -f t1/src/main.jex ] && [ -d t1/lib ] && [ -d t1/scenes ] && [ -d t1/shaders ] && [ -d t1/assets/sprites ] || { echo "jene test: setup makes every folder"; exit 1; }
grep -q 'g.rect' t1/src/main.jex && ! grep -q 'TileMap' t1/src/main.jex || { echo "jene test: the -term starter"; exit 1; }
"$J" setup t2 -2d >/dev/null; grep -q 'TileMap' t2/src/main.jex && grep -q 'Body::make' t2/src/main.jex && grep -q 'Camera::make' t2/src/main.jex && grep -q 'Sprites::load' t2/src/main.jex || { echo "jene test: the -2d starter"; exit 1; }
[ "$(head -c 8 t2/assets/sprites/hero.png | od -An -tx1 | tr -d ' \n')" = "89504e470d0a1a0a" ] || { echo "jene test: the hero picture is a PNG"; exit 1; }
grep -q 'image.hero' t2/t2.jene || { echo "jene test: the project file names the picture"; exit 1; }
"$J" setup t3 -pro >/dev/null; [ -f t3/README.md ] && grep -q 'TileMap' t3/src/main.jex || { echo "jene test: -pro"; exit 1; }
rc=0; "$J" setup t4 -3d >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] && [ ! -d t4 ] || { echo "jene test: -3d is refused (no folder)"; exit 1; }
rc=0; "$J" setup t5 -nothing >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "jene test: a wrong mode is 2"; exit 1; }
rc=0; "$J" setup t1 >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "jene test: an existing folder is refused"; exit 1; }
# the -2d starter builds and draws (the libraries gamelib png sprite tilemap phys2d must be installed: jex lib install NAME); skipped without a compiler or the libraries
if [ -x "$JP" ] && command -v "${JCMP:-jexcmp}" >/dev/null 2>&1 && [ -f "$HOME/.j2k/Library/gamelib.j" ] && [ -f "$HOME/.j2k/Library/sprite.j" ] && [ -f "$HOME/.j2k/Library/tilemap.j" ] && [ -f "$HOME/.j2k/Library/phys2d.j" ] && [ -f "$HOME/.j2k/Library/png.j" ]; then
  ( cd t2 && "$J" -b >/dev/null 2>&1 && [ -x bin/t2 ] && ( sleep 3; printf '\033'; sleep 1 ) | timeout 40 "$JP" -w 60 -h 24 ./bin/t2 2>/dev/null | grep -a -q '48;2;70;190;80' ) || { echo "jene test: the -2d starter does not build or draw"; exit 1; }
fi
echo "jene test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
