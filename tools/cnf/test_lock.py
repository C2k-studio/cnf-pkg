# test_lock.py CNF: `cnf install zz` on a screen (a pty), with a local fixture: NO radar (owner, 2026-12-22: only the [ ] bar), the question is RED and one key answers it, y installs and the end is written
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
os.makedirs(os.path.join(fx, "dl/yy-v0.0.1")); os.makedirs(os.path.join(fx, "raw/pack")); open(os.path.join(fx, "raw/pack/status.txt"), "w").write(""); open(os.path.join(fx, "raw/sources.txt"), "w").write("")
y = os.path.join(fx, "dl/yy-v0.0.1/yy"); open(y, "w").write('#!/bin/sh\necho "yy 0.0.1"\n'); os.chmod(y, 0o755)
open(os.path.join(fx, "dl/yy-v0.0.1/SHA256SUMS"), "w").write(hashlib.sha256(open(y, "rb").read()).hexdigest() + "  yy\n")
subprocess.run(["cp", cnf, os.path.join(fx, "bin/cnf")])
env = dict(os.environ, JCMPTOOLS_RAW="file://" + os.path.join(fx, "raw"), JCMPTOOLS_DL="file://" + os.path.join(fx, "dl"), TERM="xterm", HOME=T)
env.pop("CMF_API", None)
pid, fd = pty.fork()
if pid == 0:
    os.chdir(os.path.join(fx, "bin")); os.execve("./cnf", ["cnf", "install", "zz"], env)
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
expect("no radar: no frame is drawn over itself", len(re.findall(r"\x1b\[\d+A", s)) == 0)
expect("no radar: no TARGET LOCKED", "TARGET LOCKED" not in plain and "looking for the target" not in plain)
expect("no radar sound or spinner on the screen", "radar" not in plain.lower() and not re.search("[\u280b\u2819\u2839\u2838\u283c\u2834\u2826\u2827\u2807\u280f]", plain))
expect("the question is red", "\x1b[91m" in s and "[y/n]" in plain)
expect("no satellite", "satellite" not in plain.lower() and "READY" not in plain)
expect("y installs", os.path.exists(os.path.join(fx, "bin/zz")))
expect("the end is written", "installed zz" in plain)
print("cnf lock test:", "ok" if not bad else "FAIL")
sys.exit(1 if bad else 0)
