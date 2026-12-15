# test_live.py AIRC: `airc scan wifi` in a pty with a pretend app (test_fakeapp.py answers the command wifi): the radar is drawn, the colours are there, q leaves and the list is written.
import os, pty, re, select, struct, fcntl, termios, subprocess, sys, tempfile, time
airc = sys.argv[1]
here = os.path.dirname(os.path.abspath(__file__))
sock = os.path.join(tempfile.mkdtemp(), "app.sock")
srv = subprocess.Popen([sys.executable, os.path.join(here, "test_fakeapp.py")], env=dict(os.environ, FAKE_SOCK=sock))
time.sleep(1)
bad = 0
def expect(name, ok):
    global bad
    if not ok: print("FAIL", name); bad += 1
pid, fd = pty.fork()
if pid == 0:
    os.execve(airc, ["airc", "scan", "wifi"], dict(os.environ, CMF_API=sock))
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 40, 44, 0, 0))
out = b""; t = time.time(); sent = False
while time.time() - t < 12:
    r, _, _ = select.select([fd], [], [], 0.1)
    if r:
        try: d = os.read(fd, 16384)
        except OSError: break
        if not d: break
        out += d
    if not sent and time.time() - t > 7: os.write(fd, b"q"); sent = True
srv.kill()
s = out.decode("utf8", "replace")
plain = re.sub(r"\x1b\[[0-9;?]*[mAJKlh]", "", s).replace("\r", "")
expect("the radar frames are drawn over each other", len(re.findall(r"\x1b\[\d+A", s)) > 10)
expect("an open network is red", "\x1b[91m" in s or "\x1b[1;91m" in s)
expect("a weak network is yellow", "\x1b[93m" in s or "\x1b[1;93m" in s)
expect("a new network is green", "\x1b[92m" in s or "\x1b[1;92m" in s)
expect("q leaves and the list is written", "networks (the last look)" in plain and "CafeFree" in plain and "WPA3" in plain)
expect("a network that came later is in the list", "NewAfter5s" in plain)
widest = 0
for fr in re.split(r"\x1b\[\d+A", s)[:-2]:
    for l in re.sub(r"\x1b\[[0-9;?]*[mKJlh]", "", fr).replace("\r", "").split("\n"): widest = max(widest, len(l))
expect("no line is wider than the screen (44)", widest < 44)
print("airc live test:", "ok" if not bad else "FAIL")
sys.exit(1 if bad else 0)
