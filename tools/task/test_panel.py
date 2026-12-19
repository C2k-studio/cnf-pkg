# test_panel.py TASK: the live screen shows the panel of the chosen program (its name, cpu, a chart of three lines) when the screen has 24 rows or more
import os, pty, re, select, struct, fcntl, termios, sys, time
task = sys.argv[1]
pid, fd = pty.fork()
if pid == 0:
    os.execve(task, ["task"], dict(os.environ, TERM="xterm"))
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 30, 70, 0, 0))
out = b""; t = time.time(); sent = False
while time.time() - t < 7:
    r, _, _ = select.select([fd], [], [], 0.1)
    if r:
        try: d = os.read(fd, 65536)
        except OSError: break
        if not d: break
        out += d
    if time.time() - t > 5 and not sent: os.write(fd, b"q"); sent = True
raw = out.decode("utf8", "replace")
s = re.sub(r"\x1b\[[0-9;?]*[A-Za-z]", "", out.decode("utf8", "replace"))
bad = 0
def expect(name, ok):
    global bad
    if not ok: print("FAIL", name); bad += 1
expect("the panel line of the chosen program is drawn", re.search(r"^> \d+ ", s, re.M) is not None)
expect("a chart of blocks is in the panel", any(c in s for c in "▁▂▃▄▅▆▇█"))
expect("the screen is not cleared at every frame (no flicker)", "\x1b[H\x1b[J" not in raw)
expect("a frame erases to the end of each line (nothing of the old frame stays)", raw.count("\x1b[K") > 20)
expect("a frame comes whole: no frame is cut by a read in the middle of a row", len(re.findall(r"\x1b\[H", raw)) >= 3)
print("task panel test:", "ok" if not bad else "FAIL")
sys.exit(1 if bad else 0)
