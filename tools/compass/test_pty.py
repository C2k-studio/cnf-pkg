# the radar of the compass on a pty: frames drawn over each other, the letter N, the degrees; q leaves
import os, pty, re, select, struct, fcntl, termios, sys, time
p, sock = sys.argv[1], sys.argv[2]
pid, fd = pty.fork()
if pid == 0:
    os.execve(p, ["compass"], dict(os.environ, CMF_API=sock, TERM="xterm"))
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 30, 60, 0, 0))
out = b""; t = time.time(); sent = False
while time.time() - t < 6:
    r, _, _ = select.select([fd], [], [], 0.1)
    if r:
        try: d = os.read(fd, 65536)
        except OSError: break
        if not d: break
        out += d
    if time.time() - t > 3 and not sent: os.write(fd, b"q"); sent = True
s = out.decode("utf8", "replace")
plain = re.sub(r"\x1b\[[0-9;?]*[A-Za-z]", "", s).replace("\r", "")
bad = 0
def expect(name, ok):
    global bad
    if not ok: print("FAIL", name); bad += 1
expect("the app is asked for no glow while the radar turns, and gets it back", "\x1b]7777;glow;off\x07" in s and "\x1b]7777;glow;on\x07" in s)
expect("frames are drawn over each other", len(re.findall(r"\x1b\[\d+A", s)) > 5)
expect("the degrees and the way are on the screen", "47°" in plain and "NE" in plain)
expect("the letter N is on the radar", re.search(r"\bN\b", plain) is not None)
expect("q leaves and the way is written", plain.rstrip().endswith("NE 47"))
print("compass pty test:", "ok" if not bad else "FAIL")
sys.exit(1 if bad else 0)
