#!/bin/sh
# builds qrcode into _out/qrcode (needs jexcmp 1.2.44.0 or newer and the libraries deflate, png, qr: J2K_PATH or cnf install; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" qrcode.jex -o _out/qrcode
echo "built _out/qrcode"
