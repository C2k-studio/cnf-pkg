#!/usr/bin/env python3
"""multiline_test.py CMSH: a command of several lines (the key New line = Ctrl-J) can be edited in every line (owner, 2026-12-23: "the cursor cannot be moved into a previous
line"): Up / Down / Left at the start / Right at the end move between the lines, the screen (a pyte terminal) shows all the lines and the cursor on the right place, Delete at the
end joins the next line, Enter runs all of the lines (the ones below the cursor too). Needs `pip install pyte`; skipped without it."""
import fcntl, os, pty, select, struct, sys, tempfile, termios, time
try: import pyte
except ImportError: print("cmsh multiline: skipped (needs pyte)"); sys.exit(0)
exe = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else "_out/cmsh")
UP, DOWN, RIGHT, LEFT, DEL = b"\x1b[A", b"\x1b[B", b"\x1b[C", b"\x1b[D", b"\x1b[3~"
def session(steps, rows=24, cols=60):
    d = tempfile.mkdtemp()
    env = dict(os.environ, HOME=d, TERM="xterm-256color", PS1="")
    pid, fd = pty.fork()
    if pid == 0: os.execve(exe, [exe], env)
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", rows, cols, 0, 0))
    scr = pyte.Screen(cols, rows); st = pyte.ByteStream(scr)
    def drain(t):
        end = time.time() + t
        while time.time() < end:
            r, _, _ = select.select([fd], [], [], 0.05)
            if r:
                try: st.feed(os.read(fd, 65536))
                except OSError: return
    drain(1.5)
    shots = []
    for s in steps:
        if s == "SHOT": shots.append(([l.rstrip() for l in scr.display], scr.cursor.y, scr.cursor.x)); continue
        os.write(fd, s); drain(0.35)
    drain(0.8)
    out = [l.rstrip() for l in scr.display]
    try: os.kill(pid, 9)
    except OSError: pass
    try: os.waitpid(pid, 0)
    except OSError: pass
    return shots, out
n = bad = 0
def check(what, ok, extra=""):
    global n, bad
    n += 1
    if not ok: bad += 1; print("FAIL", what, str(extra)[:600])
def lines_with(display, word): return [i for i, l in enumerate(display) if word in l]
# three lines, Up Up to the first, type X at its start, Enter: all three run
shots, out = session([b"echo one", b"\n", b"echo two", b"\n", b"echo three", UP, UP, b"\x01", b"X", "SHOT", b"\r"])
disp, cy, cx = shots[0]
r1, r2, r3 = lines_with(disp, "Xecho one"), lines_with(disp, "echo two"), lines_with(disp, "echo three")
check("all three lines are on the screen after two Up", r1 and r2 and r3 and r1[0] < r2[0] < r3[0], disp[:8])
check("the cursor is on the first line after Ctrl-A and X (right after X)", r1 and cy == r1[0] and cx == len(disp[r1[0]][:disp[r1[0]].index("Xecho")]) + 1, (cy, cx, disp[:6]))
check("Enter runs the three lines: Xecho one fails, two and three print", any(l.strip() == "two" for l in out) and any(l.strip() == "three" for l in out), out[:14])
# Down goes back to the last line; Left at the start of a line goes to the end of the line above
shots, out = session([b"echo a", b"\n", b"echo b", UP, DOWN, b"!", "SHOT"])
disp, cy, cx = shots[0]
check("Up then Down: the cursor is back on the last line (the ! is typed there)", lines_with(disp, "echo b!") != [] and cy == lines_with(disp, "echo b!")[0], (cy, disp[:5]))
shots, out = session([b"echo a", b"\n", b"echo b", b"\x01", LEFT, b"?", "SHOT"])
disp, cy, cx = shots[0]
check("Left at the start of the second line: the end of the first line (the ? is typed there)", lines_with(disp, "echo a?") != [] and lines_with(disp, "echo b") != [], disp[:5])
# Delete at the end of a line joins the next one
shots, out = session([b"echo a", b"\n", b"echo b", UP, b"\x05", DEL, "SHOT"])
disp, cy, cx = shots[0]
check("Delete at the end of the first line joins the second: one line `echo aecho b`", lines_with(disp, "echo aecho b") != [], disp[:5])
# a single line still has history on Up (nothing is broken for the common case)
shots, out = session([b"echo first", b"\r", b"echo second", b"\r", UP, "SHOT"])
disp, cy, cx = shots[0]
check("a one-line command: Up brings the history back", any("echo second" in l and l.count("echo") == 1 for l in disp[-6:]), disp[-8:])
if bad: print("cmsh multiline: %d of %d checks failed" % (bad, n)); sys.exit(1)
print("cmsh multiline: ok (%d checks)" % n)
