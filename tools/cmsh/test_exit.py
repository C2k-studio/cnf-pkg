# test_exit.py CMSH: a script that says `exit` ends only the script, the shell stays (owner, 2026-12-19: ./configure of nginx ended with `exit 1` and the whole session was gone);
# a script of the usual kind (#!/bin/sh) runs in a process of its own: Ctrl-C reaches it and the prompt comes back; a script of cmsh (#!cmsh) that is run here ends at its `exit` too
import os, pty, re, select, struct, sys, tempfile, time, fcntl, termios
cmsh = sys.argv[1]
T = tempfile.mkdtemp()
def w(name, text, mode=0o755):
    p = os.path.join(T, name); os.makedirs(os.path.dirname(p), exist_ok=True); open(p, "w").write(text); os.chmod(p, mode)
w("ok.sh", "#!/bin/sh\necho fine\nexit 0\n")
w("f1.sh", "#!/bin/sh\nexit 1\n")
w("n.cm", "#!cmsh\necho native\nexit 3\necho NOT-REACHED\n")
w("auto/configure", 'cat objs/autotest.c\necho "auto/configure: error: C compiler cc is not found" >&2\nexit 1\n', 0o644)
w("configure", "#!/bin/sh\n. auto/configure\n")
w("loop.sh", "#!/bin/sh\nwhile true; do sleep 1; done\n")
bad = 0
def session(steps):
    pid, fd = pty.fork()
    if pid == 0:
        os.chdir(T); os.execve(cmsh, ["cmsh"], dict(os.environ, HOME=T, TERM="xterm"))
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 30, 80, 0, 0))
    out = b""
    def rd(t):
        nonlocal out
        end = time.time() + t
        while time.time() < end:
            r, _, _ = select.select([fd], [], [], 0.1)
            if r:
                try: out += os.read(fd, 65536)
                except OSError: return
    rd(1.5)
    for s, t in steps: os.write(fd, s); rd(t)
    alive = os.waitpid(pid, os.WNOHANG)[0] == 0
    os.write(fd, b"\x03exit\r"); rd(0.3)
    txt = re.sub(rb"\x1b\[[0-9;?]*[A-Za-z]|\x1b\][^\x07]*\x07", b"", out).decode("utf8", "replace")
    return alive, txt
def expect(name, ok):
    global bad
    if not ok: print("FAIL", name); bad += 1
for cmd, name in ((b"./ok.sh", "a script that ends with exit 0"), (b"./f1.sh", "a script that ends with exit 1"), (b"./configure", "a configure that fails (nginx)"), (b"./n.cm", "a script of cmsh"), (b"source n.cm", "source")):
    alive, txt = session([(cmd + b"\r", 1.5), (b"echo STILL-HERE\r", 1.5)])
    expect(name + ": the shell is still there", alive and "STILL-HERE" in txt.replace("echo STILL-HERE", ""))
alive, txt = session([(b"./n.cm\r", 1.5)])
expect("a script of cmsh stops at its exit", "NOT-REACHED" not in txt.replace("echo NOT-REACHED", ""))
alive, txt = session([(b"./loop.sh\r", 1.5), (b"\x03", 1.0), (b"echo BACK\r", 1.5)])
expect("Ctrl-C ends a script of the usual kind and the prompt comes back", alive and "BACK" in txt.replace("echo BACK", ""))
print("cmsh exit test:", "ok" if not bad else "FAIL")
sys.exit(1 if bad else 0)
