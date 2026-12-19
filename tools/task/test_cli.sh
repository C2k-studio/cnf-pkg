#!/bin/sh
# test_cli.sh: the standard of docs/CLI-STANDARD.md for a wrong option: exit 2, the word marked with ^, the options listed (run by test.sh)
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null 2>&1
B="$PWD/_out/task"
rc=0; got=$("$B" --zzqqx </dev/null 2>&1) || rc=$?
[ "$rc" = 2 ] || { echo "task test: a wrong option must exit 2 (got $rc)"; exit 1; }
case "$got" in *'unknown option "--zzqqx"'*'^^^^^^^'*'options: '*) ;; *) echo "task test: the message of a wrong option: $got"; exit 1 ;; esac
# task service: a program that holds a listening socket is found with --all (and by its name); a name that nothing has exits 1; --json is JSON
python3 -I -c "
import socket, subprocess, sys, json, time
s = socket.socket(); s.bind(('127.0.0.1', 0)); s.listen(1)
import os
r = subprocess.run([sys.argv[1], 'service', '--all', '--json'], capture_output=True, text=True)
d = json.loads(r.stdout)
me = [x for x in d['services'] if x['pid'] == os.getpid()]
assert me and me[0]['sockets'] >= 1, 'the listening program is not in the list'
r = subprocess.run([sys.argv[1], 'service', 'python'], capture_output=True, text=True)
assert 'pid ' + str(os.getpid()) in r.stdout, 'service NAME'
r = subprocess.run([sys.argv[1], 'service', 'no_such_' + 'service_zz'], capture_output=True, text=True)
assert r.returncode == 1, 'no such service must exit 1'
" "$B" || { echo "task test: service"; exit 1; }
"$B" help service | grep -q "^USAGE   task service" || { echo "task test: help service"; exit 1; }
"$B" --words | grep -q "^cmd   service" || { echo "task test: words service"; exit 1; }
echo "task cli test: ok"
