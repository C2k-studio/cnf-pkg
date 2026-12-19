#!/usr/bin/env python3
"""check_ctrlc.py [--hangup]: does Ctrl-C stop every tool, and leave nothing behind? With --hangup the session dies instead (the terminal is closed: the pty goes away): the tool must end too, not hang (owner, 2026-12-19: "can Ctrl-C cut everything yet?")
Each command runs on a pty (a terminal), Ctrl-C (the byte 3) is typed after 2 seconds; it must end within 3 seconds, and no child process of it may be left.
usage: python3 tools/_gh/check_ctrlc.py [NAME...]   (the names of the cases below)"""
import functools, http.server, os, pty, select, signal, socket, struct, subprocess, sys, tempfile, threading, time, fcntl, termios
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def exe(t):
    for c in (f"{root}/{t}/dist/{t}", f"{root}/{t}/_out/{t}"):
        if os.path.isfile(c): return c
    return None
T = tempfile.mkdtemp()
class Slow(http.server.BaseHTTPRequestHandler):                 # a server that sends a file very slowly, and a page that never ends
    def log_message(self, *a): pass
    def do_GET(self):
        self.send_response(200); self.send_header("Content-Length", "50000000"); self.end_headers()
        try:
            for i in range(600): self.wfile.write(b"x" * 10000); time.sleep(0.1)
        except Exception: pass
srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), Slow)
threading.Thread(target=srv.serve_forever, daemon=True).start()
URL = "http://127.0.0.1:%d/file.bin" % srv.server_address[1]
fake_sock = os.path.join(T, "app.sock")
fake = subprocess.Popen([sys.executable, f"{root}/airc/test_fakeapp.py"], env=dict(os.environ, FAKE_SOCK=fake_sock, FAKE_BT_DELAY="4"))
time.sleep(1)
cases = {
 "cgate get (a slow file)": ("cgate", ["get", URL, "-P", T + "/dl"], {}),
 "cgate URL (one file)": ("cgate", [URL, "-o", T + "/one.bin"], {}),
 "airc scan (all ports, slow)": ("airc", ["scan", "127.0.0.1", "-p", "1-65535", "-t", "3000"], {}),
 "airc scan lan": ("airc", ["scan", "lan"], {"CMF_API": fake_sock}),
 "airc scan wifi (the app)": ("airc", ["scan", "wifi"], {"CMF_API": fake_sock}),
 "airc scan bluetooth (the app)": ("airc", ["scan", "bluetooth"], {"CMF_API": fake_sock}),
 "airc vuln (a page that never ends)": ("airc", ["vuln", URL], {}),
 "airc ping (many)": ("airc", ["ping", "-c", "50", "-i", "1", "127.0.0.1"], {}),
 "airc tcp -l (waits)": ("airc", ["tcp", "-l", "45999"], {}),
 "nc -l (waits)": ("nc", ["-l", "45998"], {}),
 "compass (the app)": ("compass", [], {"CMF_API": fake_sock}),
 "task (live)": ("task", [], {}),
 "watch": ("watch", ["-n", "1", "date"], {}),
 "cnf scanup": ("cnf", ["scanup"], {}),
 "cnf search": ("cnf", ["search", "zzz"], {}),
 "cnf scanbug": ("cnf", ["scanbug"], {}),
}
HANG = "--hangup" in sys.argv
want = [a for a in sys.argv[1:] if not a.startswith("--")]
bad = 0
for name, (tool, args, extra) in cases.items():
    if want and not any(w in name for w in want): continue
    b = exe(tool)
    if not b: print("skip", name, "(no program)"); continue
    env = dict(os.environ, TERM="xterm", HOME=T, TMPDIR=T)
    env.pop("CMF_API", None); env.update(extra)
    pid, fd = pty.fork()
    if pid == 0:
        os.execve(b, [tool] + args, env)
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 40, 60, 0, 0))
    t0 = time.time(); sent = False; done = False; status = None
    while time.time() - t0 < 9:
        if fd >= 0:
            r, _, _ = select.select([fd], [], [], 0.1)
            if r:
                try: os.read(fd, 65536)
                except OSError: pass
        else: time.sleep(0.1)
        if not sent and time.time() - t0 > 2:
            if HANG: os.close(fd); fd = -1                                  # the session dies: nobody holds the terminal any more
            else: os.write(fd, b"\x03")
            sent = True; t_sent = time.time()
        p, st = os.waitpid(pid, os.WNOHANG)
        if p: done = True; status = st; break
    took = (time.time() - t_sent) if sent and done else None
    leftover = subprocess.run(["pgrep", "-g", str(pid)], capture_output=True, text=True).stdout.split()
    ok = done and took is not None and took <= 3 and not [x for x in leftover if x != str(pid)]
    if not done:
        os.kill(pid, signal.SIGKILL)
        try: os.waitpid(pid, 0)
        except Exception: pass
    sess = subprocess.run(["pgrep", "-s", str(pid)], capture_output=True, text=True).stdout.split()
    left = [x for x in sess if x != str(pid)]
    if left: ok = False
    for x in left:
        try: os.kill(int(x), signal.SIGKILL)
        except Exception: pass
    print(("ok   " if ok else "FAIL ") + name + ("" if ok else "  (%s, left behind: %s)" % ("stopped in %.1f s" % took if took is not None else "did not stop in 7 s", left)))
    bad += 0 if ok else 1
fake.kill(); srv.shutdown()
print("--- %d failed" % bad)
sys.exit(1 if bad else 0)
