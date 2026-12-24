#!/usr/bin/env python3
"""pair_click_test.py FCODE: a pty test: brackets and quotes get their pair (keys one by one, and a few letters sent at once), the closing one steps over,
and a tap on a hint of the line of keys runs its action (the first hint is Save)."""
import fcntl, os, pty, select, struct, sys, tempfile, termios, time
exe = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else "_out/fcode")
def session(steps):
    d = tempfile.mkdtemp(); f = os.path.join(d, "t.txt"); open(f, "w").write("")
    env = dict(os.environ, HOME=d, TERM="xterm-256color")
    pid, fd = pty.fork()
    if pid == 0: os.execve(exe, [exe, f], env)
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 24, 80, 0, 0))
    def drain(t):
        end = time.time() + t
        while time.time() < end:
            r, _, _ = select.select([fd], [], [], 0.05)
            if r:
                try: os.read(fd, 65536)
                except OSError: return
    drain(0.8)
    for kind, data in steps:
        if kind == "keys":
            for b in data: os.write(fd, bytes([b])); drain(0.05)
        else: os.write(fd, data); drain(0.4)
    os.write(fd, b"\x13"); drain(0.4); os.write(fd, b"\x11"); drain(0.3)
    try: os.kill(pid, 9)
    except OSError: pass
    try: os.waitpid(pid, 0)
    except OSError: pass
    return open(f).read()
n = bad = 0
def check(what, got, want):
    global n, bad
    n += 1
    if got != want: bad += 1; print("FAIL", what, "got", repr(got), "want", repr(want))
check("keys one by one: pairs and step over", session([("keys", b'f(a[1]{x}"q"')]), 'f(a[1]{x}"q")\n')
check("a few letters at once that end with a bracket", session([("send", b"call(")]), "call()\n")
check("a bracket before a word is not paired for a bracket the word needs", session([("keys", b"(")]), "()\n")
check("a tap on the first hint of the line of keys saves", session([("send", b"abc"), ("send", b"\x1b[<0;3;23M"), ("send", b"\x1b[<0;3;23m")]), "abc\n")
if bad: print("fcode pair/click: %d of %d failed" % (bad, n)); sys.exit(1)
print("fcode pair/click: ok (%d checks)" % n)
