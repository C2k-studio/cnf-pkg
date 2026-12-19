#!/usr/bin/env python3
# authcli sync help supabase on a screen: the SQL is in a box, the key c copies it (OSC 52 outside the app), another key does not; in a pipe the text is plain
import base64, fcntl, os, pty, re, select, struct, subprocess, sys, tempfile, termios, time
A = sys.argv[1]
def run(key):
    pid, fd = pty.fork()
    if pid == 0:
        env = dict(os.environ, HOME=tempfile.mkdtemp()); env.pop("CMF_API", None)
        os.execve(A, [A, "sync", "help", "supabase"], env)
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 40, 70, 0, 0))
    out = b""; t = time.time(); sent = False
    while time.time() - t < 5:
        r, _, _ = select.select([fd], [], [], 0.1)
        if r:
            try: d = os.read(fd, 65536)
            except OSError: break
            if not d: break
            out += d
        if not sent and b"go on:" in out: time.sleep(0.2); os.write(fd, key); sent = True
    return out.decode("utf8", "replace")
bad = 0
def expect(n, ok):
    global bad
    if not ok: print("FAIL", n); bad += 1
s = run(b"c")
expect("a box", "┌" in s and "└" in s and "│ create policy" in s.replace('"own row"', "").replace("  ", " ") or "│ create table" in s)
m = re.search(r"\x1b\]52;c;([^\x07]*)\x07", s)
expect("c copies the SQL", m is not None and base64.b64decode(m.group(1)).decode().startswith("create table if not exists\n"))
expect("the copied text has no box", m is not None and "│" not in base64.b64decode(m.group(1)).decode())
expect("another key does not copy", "\x1b]52" not in run(b"x"))
p = subprocess.run([A, "sync", "help", "supabase"], capture_output=True, text=True, env=dict(os.environ, HOME=tempfile.mkdtemp()))
expect("in a pipe: plain text, no box, no waiting", "create policy" in p.stdout and "┌" not in p.stdout)
print("authcli box test:", "ok" if not bad else "FAILED"); sys.exit(1 if bad else 0)
