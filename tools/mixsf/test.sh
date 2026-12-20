#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
P="$PWD/_out/mixsf"
[ "$("$P" --version)" = "mixsf $(cat VERSION)" ] || { echo "mixsf test: --version differs from VERSION"; exit 1; }
"$P" --help >/dev/null || { echo "mixsf test: --help"; exit 1; }
[ ! -f wav.j ] || { echo "mixsf test: wav.j must not be here (the library <wav> of Jcmp-libs is used)"; exit 1; }
grep -q "#import <wav>" mixsf.jex || { echo "mixsf test: mixsf must import <wav>"; exit 1; }
python3 mixsf_test.py "$P"
sh "$CLI_DIR/test_cli.sh" || exit 1
