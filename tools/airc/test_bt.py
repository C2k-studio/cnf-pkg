# test_bt.py AIRC: `airc scan bluetooth` in a pty with a pretend app whose Bluetooth scan takes 4 s (like the real one): the radar must keep drawing and q must work while the app is busy
# (owner 2026-12-15: "scan bt hangs"), and then the devices are listed.
import os, pty, re, select, struct, fcntl, termios, subprocess, sys, tempfile, time
airc = sys.argv[1]
here = os.path.dirname(os.path.abspath(__file__))
sock = os.path.join(tempfile.mkdtemp(), "app.sock")
log = os.path.join(os.path.dirname(sock), "requests.log")
srv = subprocess.Popen([sys.executable, os.path.join(here, "test_fakeapp.py")], env=dict(os.environ, FAKE_SOCK=sock, FAKE_BT_DELAY="4", FAKE_LOG=log))
time.sleep(1)
bad = 0
def expect(name, ok):
    global bad
    if not ok: print("FAIL", name); bad += 1
pid, fd = pty.fork()
if pid == 0:
    os.execve(airc, ["airc", "scan", "bluetooth"], dict(os.environ, CMF_API=sock))
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 40, 60, 0, 0))
out = b""; t = time.time(); sent = False; frames_early = 0; left = None; pressed = False; down = False; pressed_at = 0
while time.time() - t < 14:
    r, _, _ = select.select([fd], [], [], 0.1)
    if r:
        try: d = os.read(fd, 16384)
        except OSError: break
        if not d: break
        out += d
    if time.time() - t > 2.5 and frames_early == 0:
        frames_early = len(re.findall(rb"\x1b\[\d+A", out))               # frames drawn in the first 2.5 s, while the app is still scanning
    if time.time() - t > 6.5 and not pressed: os.write(fd, b"p"); pressed = True; pressed_at = time.time()          # pair with the chosen (the first) device
    if pressed and time.time() - pressed_at > 1.0 and not down: os.write(fd, b"\x1b[B"); os.write(fd, b"u"); down = True          # the arrow down, then unpair the second
    if down and time.time() - pressed_at > 2.5 and not sent: os.write(fd, b"q"); sent = True; left = time.time()
    if left and time.time() - left > 3: break
srv.kill()
s = out.decode("utf8", "replace")
plain = re.sub(r"\x1b\[[0-9;?]*[mAJKlh]", "", s).replace("\r", "")
expect("the radar is drawn at once, while the app still scans (%d frames in 2.5 s)" % frames_early, frames_early >= 8)
expect("the devices are listed after q", "Headset" in plain)
req = open(log).read() if os.path.exists(log) else ""
expect("p asked the app to pair the first device", "b'btpair', b'11:22:33:44:55:66'" in req)
expect("the arrow and u asked to unpair the second device", "b'btunpair', b'11:22:33:44:55:77'" in req)
expect("q leaves quickly", left is not None and "Headset" in plain)
try:
    os.waitpid(pid, os.WNOHANG)
except OSError: pass
print("airc bt test:", "ok" if not bad else "FAIL")
sys.exit(1 if bad else 0)
