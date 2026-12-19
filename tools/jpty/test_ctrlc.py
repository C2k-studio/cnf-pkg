# Ctrl-C pressed again and again ends a program that ignores SIGINT (the group in front is told again: INT, then TERM, then KILL); the shell stays
import os, subprocess, sys, time, select
J = os.path.join(os.path.dirname(os.path.abspath(__file__)), "_out", "jpty")
SH = "/data/data/com.termux/files/usr/bin/sh"
p = subprocess.Popen([J, SH], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
def rd(t):
    out = b""; end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([p.stdout], [], [], 0.2)
        if r:
            d = os.read(p.stdout.fileno(), 4096)
            if not d: break
            out += d
    return out
def w(b): p.stdin.write(b); p.stdin.flush()
rd(0.8)
# job control on: the program in front gets a group of its own; it ignores INT and TERM, only KILL ends it
w(b"set -m; sh -c 'trap \"\" INT TERM; while :; do sleep 1; done'\n"); rd(1.5)
for i in range(7):
    w(b"\x03"); time.sleep(0.15)
o = rd(2.5)
w(b"echo $((40000+2))\n")
o2 = rd(2)
w(b"exit\n")
try: p.wait(timeout=3)
except Exception: p.kill()
ok = b"40002" in o2
print("jpty ctrl-c test:", "ok" if ok else "FAILED (the shell did not come back: %r)" % (o + o2)[-200:])
sys.exit(0 if ok else 1)
