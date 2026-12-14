#!/bin/sh
# python: the launcher, without the Python itself (that is a download of 40 MB): the messages when the folder python-android is missing or is
# wrong, and what the launcher is called as. With python-android next to a copy of the launcher it also runs a program (skipped otherwise).
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
P="$PWD/_out/python"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cp "$P" "$T/python"
# 1. no folder python-android: it says how to get it, and fails with 1
rc=0; out=$("$T/python" -c 'print(1)' 2>&1) || rc=$?
[ "$rc" = 1 ] && echo "$out" | grep -q "python-android is missing" && echo "$out" | grep -q "cnf install python" || { echo "python test: no folder: rc=$rc $out"; exit 1; }
# the other names of the launcher say the same
for n in python3 pip yt-dlp; do cp "$P" "$T/$n"; rc=0; out=$("$T/$n" 2>&1) || rc=$?; [ "$rc" = 1 ] && echo "$out" | grep -q "cnf install python" || { echo "python test: $n without the folder: rc=$rc $out"; exit 1; }; done
# 2. a folder without the library: it says that it cannot load libpython
mkdir -p "$T/python-android/lib/python3.14"
rc=0; out=$("$T/python" 2>&1) || rc=$?
[ "$rc" = 1 ] && echo "$out" | grep -q "cannot load libpython3.14.so" || { echo "python test: no library: rc=$rc $out"; exit 1; }
# 3. the real folder (cnf install python put it next to the programs of the person): a program is run, with the certificates set
REAL=""
for d in "$HOME/.local/bin" "${PREFIX:-/data/data/com.termux/files/usr}/bin"; do [ -d "$d/python-android/lib/python3.14" ] && REAL="$d" && break; done
if [ -n "$REAL" ]; then
    rm -rf "$T/python-android"; ln -s "$REAL/python-android" "$T/python-android"
    [ "$("$T/python" -c 'print(6 * 7)' 2>&1)" = "42" ] || { echo "python test: a program"; exit 1; }
    "$T/python" -c 'import os; print(os.environ["SSL_CERT_FILE"])' 2>&1 | grep -q "cert.pem" || { echo "python test: SSL_CERT_FILE is set"; exit 1; }
else
    echo "python test: the run of a program was skipped (cnf install python first)"
fi
echo "python tests: ok"
