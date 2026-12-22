# test_noisy.py CNF: a tool that writes to the screen when it is asked its version ("CANNOT LINK EXECUTABLE", a usage page) must not reach the screen of `cnf scanup` (there is no picture any more: the radar is off)
# (owner, 2026-12-19: pieces of the radar were left on the screen after `cnf search`): the text of the tool never reaches the screen and every frame has the same number of lines
import functools, http.server, os, pty, re, select, struct, fcntl, termios, sys, tempfile, threading, time
cnf = sys.argv[1]
T = tempfile.mkdtemp()
raw = os.path.join(T, "raw"); os.makedirs(raw); b = os.path.join(T, "bin"); os.makedirs(b)
names = ["noisy"] + ["quiet%d" % i for i in range(8)]
open(os.path.join(raw, "tools.txt"), "w").write("".join("%s|a test tool|basics\n" % n for n in names))
open(os.path.join(raw, "versions.txt"), "w").write("".join("%s 1.0.0\n" % n for n in names))
def tool(name, body):
    p = os.path.join(b, name); open(p, "w").write("#!/bin/sh\n" + body); os.chmod(p, 0o755)
    open(os.path.join(b, "." + name + ".version"), "w").write("1.0.0\n")
tool("noisy", 'echo "NOISE-ON-STDERR line one" >&2; echo "NOISE-USAGE a long usage page"; echo "noisy 1.0.0"\n')
for n in names[1:]: tool(n, 'echo "%s 1.0.0"\n' % n)
os.remove(os.path.join(b, ".noisy.version"))                      # no mark: cnf has to ask the program itself
class Q(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Q, directory=raw))
threading.Thread(target=srv.serve_forever, daemon=True).start()
env = dict(os.environ, HOME=T, PREFIX=T, JCMPTOOLS_RAW="http://127.0.0.1:%d" % srv.server_address[1], JC_PKG_INDEX=os.path.join(T, "none.json"), TERM="xterm")
env.pop("CMF_API", None)
open(os.path.join(T, "none.json"), "w").write("[]")
pid, fd = pty.fork()
if pid == 0:
    os.execve(cnf, ["cnf", "scanup"], env)
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 40, 60, 0, 0))
out = b""; t = time.time()
while time.time() - t < 40:
    r, _, _ = select.select([fd], [], [], 0.1)
    if r:
        try: d = os.read(fd, 65536)
        except OSError: break
        if not d: break
        out += d
s = out.decode("utf8", "replace")
bad = 0
def expect(name, ok):
    global bad
    if not ok: print("FAIL", name); bad += 1
expect("the text of the tool is not on the screen", "NOISE" not in s)
expect("no radar (owner, 2026-12-22): no frame is drawn over itself", len(re.findall(r"\x1b\[\d+A", s)) == 0)
print("cnf noisy tool test:", "ok" if not bad else "FAIL")
sys.exit(1 if bad else 0)
