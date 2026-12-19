# test_lock.py CNF: `cnf install zz` on a screen (a pty), with a local fixture: the radar turns, after a moment TARGET LOCKED, the question is RED, y installs and the end is written
import os, pty, re, select, struct, fcntl, termios, sys, tempfile, time, subprocess, hashlib
cnf = sys.argv[1]
T = tempfile.mkdtemp()
fx = os.path.join(T, "fx")
for d in ("dl/zz-v0.0.1", "raw", "bin"): os.makedirs(os.path.join(fx, d))
z = os.path.join(fx, "dl/zz-v0.0.1/zz")
open(z, "w").write('#!/bin/sh\necho "zz 0.0.1"\n'); os.chmod(z, 0o755)
open(os.path.join(fx, "dl/zz-v0.0.1/SHA256SUMS"), "w").write(hashlib.sha256(open(z, "rb").read()).hexdigest() + "  zz\n")
open(os.path.join(fx, "raw/tools.txt"), "w").write("zz|a test tool|basics\nyy|another test tool|basics\n")
open(os.path.join(fx, "raw/versions.txt"), "w").write("zz 0.0.1\nyy 0.0.1\n")
os.makedirs(os.path.join(fx, "dl/yy-v0.0.1"))
y = os.path.join(fx, "dl/yy-v0.0.1/yy"); open(y, "w").write('#!/bin/sh\necho "yy 0.0.1"\n'); os.chmod(y, 0o755)
open(os.path.join(fx, "dl/yy-v0.0.1/SHA256SUMS"), "w").write(hashlib.sha256(open(y, "rb").read()).hexdigest() + "  yy\n")
subprocess.run(["cp", cnf, os.path.join(fx, "bin/cnf")])
env = dict(os.environ, JCMPTOOLS_RAW="file://" + os.path.join(fx, "raw"), JCMPTOOLS_DL="file://" + os.path.join(fx, "dl"), TERM="xterm", HOME=T)
env.pop("CMF_API", None)
pid, fd = pty.fork()
if pid == 0:
    os.chdir(os.path.join(fx, "bin")); os.execve("./cnf", ["cnf", "install", "zz", "yy"] if os.environ.get("LOCK_TWO") else ["cnf", "install", "zz"], env)
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 40, 60, 0, 0))
out = b""; t = time.time(); sent = False
while time.time() - t < 14:
    r, _, _ = select.select([fd], [], [], 0.1)
    if r:
        try: d = os.read(fd, 65536)
        except OSError: break
        if not d: break
        out += d
    if time.time() - t > 4 and not sent: os.write(fd, b"y"); sent = True
s = out.decode("utf8", "replace")
plain = re.sub(r"\x1b\[[0-9;?]*[A-Za-z]", "", s).replace("\r", "")
bad = 0
def expect(name, ok):
    global bad
    if not ok: print("FAIL", name); bad += 1
expect("the radar is drawn over itself", len(re.findall(r"\x1b\[\d+A", s)) > 5)
expect("the target is locked", "TARGET LOCKED" in plain)
expect("a ring (the letter O) is on the dot, in green", "\x1b[92m" in s or "\x1b[1;92m" in s)
expect("the question is red", "\x1b[91m" in s and "[y/n]" in plain)
expect("no satellite", "satellite" not in plain.lower() and "READY" not in plain)
expect("y installs", os.path.exists(os.path.join(fx, "bin/zz")))
expect("the end is written", "installed zz" in plain)
if os.environ.get("LOCK_TWO"):
    frames = [f for f in re.split(r"\x1b\[\d+A", s) if "TARGET LOCKED" in f]
    last = re.sub(r"\x1b\[[0-9;?]*[A-Za-z]", "", frames[-1] if frames else "").replace("\r", "").split("\n")
    rings = sum(line.count("O") for line in last[:11])
    expect("two tools to bring: exactly two rings on the radar (found %d)" % rings, rings == 2)
print("cnf lock test:", "ok" if not bad else "FAIL")
sys.exit(1 if bad else 0)
