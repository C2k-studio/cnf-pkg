#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
P="$PWD/_out/mixsf"
[ "$("$P" --version)" = "mixsf $(cat VERSION)" ] || { echo "mixsf test: --version differs from VERSION"; exit 1; }
"$P" --help >/dev/null || { echo "mixsf test: --help"; exit 1; }
cmp -s wav.j ../denoise/wav.j || { echo "mixsf test: wav.j differs from ../denoise/wav.j (the two copies must be the same)"; exit 1; }
python3 mixsf_test.py "$P"
sh "$CLI_DIR/test_cli.sh" || exit 1
