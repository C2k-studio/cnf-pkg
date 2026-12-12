#!/bin/sh
# test_cli.sh: the standard of docs/CLI-STANDARD.md for a wrong command: exit 2, the word marked with ^, the commands listed (run by test.sh)
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null 2>&1
B="$PWD/_out/xtorch"
rc=0; got=$("$B" --zzqqx </dev/null 2>&1) || rc=$?
[ "$rc" = 2 ] || { echo "xtorch test: a wrong command must exit 2 (got $rc)"; exit 1; }
case "$got" in *'unknown command "--zzqqx"'*'^^^^^^^'*'commands: '*) ;; *) echo "xtorch test: the message of a wrong command: $got"; exit 1 ;; esac
echo "xtorch cli test: ok"
