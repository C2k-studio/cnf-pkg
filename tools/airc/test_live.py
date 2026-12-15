# test_live.py AIRC: `airc scan wifi` in a pty with a pretend app (test_fakeapp.py answers the command wifi): the radar is drawn, the colours are there, q leaves and the list is written.
import os, pty, re, select, struct, fcntl, termios, subprocess, sys, tempfile, time
airc = sys.argv[1]
here = os.path.dirname(os.path.abspath(__file__))
sock = os.path.join(tempfile.mkdtemp(), "app.sock")
log = os.path.join(os.path.dirname(sock), "requests.log")
srv = subprocess.Popen([sys.executable, os.path.join(here, "test_fakeapp.py")], env=dict(os.environ, FAKE_SOCK=sock, FAKE_LOG=log))
time.sleep(1)
bad = 0
def expect(name, ok):
    global bad
    if not ok: print("FAIL", name); bad += 1
pid, fd = pty.fork()
if pid == 0:
    os.execve(airc, ["airc", "scan", "wifi"], dict(os.environ, CMF_API=sock))
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 40, 44, 0, 0))
out = b""; t = time.time(); sent = False; step = 0; mark = 0
while time.time() - t < 16:
    r, _, _ = select.select([fd], [], [], 0.1)
    if r:
        try: d = os.read(fd, 16384)
        except OSError: break
        if not d: break
        out += d
    # j opens the box of the names: Enter takes the first (the strongest, WPA2), the password is typed, Enter joins; then q leaves
    if step == 0 and time.time() - t > 4: os.write(fd, b"j"); step = 1; mark = time.time()
    elif step == 1 and time.time() - mark > 1.2: os.write(fd, b"\r"); step = 2; mark = time.time()
    elif step == 2 and time.time() - mark > 1.0: os.write(fd, b"hunter22\r"); step = 3; mark = time.time()
    elif step == 3 and time.time() - mark > 2.0 and not sent: os.write(fd, b"q"); sent = True
srv.kill()
s = out.decode("utf8", "replace")
plain = re.sub(r"\x1b\[[0-9;?]*[mAJKlh]", "", s).replace("\r", "")
expect("the radar frames are drawn over each other", len(re.findall(r"\x1b\[\d+A", s)) > 10)
expect("an open network is red", "\x1b[91m" in s or "\x1b[1;91m" in s)
expect("a weak network is yellow", "\x1b[93m" in s or "\x1b[1;93m" in s)
expect("a new network is green", "\x1b[92m" in s or "\x1b[1;92m" in s)
expect("q leaves and the list is written", "networks (the last look)" in plain and "CafeFree" in plain and "WPA3" in plain)
expect("a network that came later is in the list", "NewAfter5s" in plain)
expect("j opens the box of the names", "Join which WiFi?" in plain)
req = open(log).read() if os.path.exists(log) else ""
expect("the compass of the app was asked (the dots go where the signal is strongest)", "b'heading'" in req)
expect("the join was asked of the app with the name, the password and the security", "b'wifijoin', b'HomeNet', b'hunter22', b'WPA2'" in req)
widest = 0; wide_line = ""
for fr in re.split(r"\x1b\[\d+A", s)[:-2]:
    for l in re.sub(r"\x1b\[[0-9;?]*[mKJlh]", "", fr).split("\n"):
        l = l.split("\r")[-1]                                   # a carriage return starts the line again: only the last part is on the screen
        if len(l) > widest: widest = len(l); wide_line = l
expect("no line is wider than the screen (44): widest %d: %r" % (widest, wide_line), widest < 44)
print("airc live test:", "ok" if not bad else "FAIL")
sys.exit(1 if bad else 0)
