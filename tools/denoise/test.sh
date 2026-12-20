#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
P="$PWD/_out/denoise"
[ "$("$P" --version)" = "denoise $(cat VERSION)" ] || { echo "denoise test: --version differs from VERSION"; exit 1; }
"$P" --help >/dev/null || { echo "denoise test: --help"; exit 1; }
[ ! -f wav.j ] || { echo "denoise test: wav.j must not be here (the library <wav> of Jcmp-libs is used)"; exit 1; }
grep -q "#import <wav>" denoise.jex || { echo "denoise test: denoise must import <wav>"; exit 1; }
python3 denoise_test.py "$P"
sh "$CLI_DIR/test_cli.sh" || exit 1
