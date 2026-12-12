#!/bin/sh
# test_cli.sh: the standard of docs/CLI-STANDARD.md for a wrong option: exit 2, the word marked with ^, the options listed (run by test.sh)
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null 2>&1
B="$PWD/_out/netscan"
rc=0; got=$("$B" --zzqqx </dev/null 2>&1) || rc=$?
[ "$rc" = 2 ] || { echo "netscan test: a wrong option must exit 2 (got $rc)"; exit 1; }
case "$got" in *'unknown option "--zzqqx"'*'^^^^^^^'*'options: '*) ;; *) echo "netscan test: the message of a wrong option: $got"; exit 1 ;; esac
echo "netscan cli test: ok"
