#!/usr/bin/env python3
"""test_inline.py AFSICLI: the player of afsicli stays where it is (the owner, 2026-12-24: "it goes to a new screen"): in a pty with a pretend mujic, the output has no
alternate screen (ESC[?1049h), shows the title and a time line, space sends `mujic pause` and then `resume`, q sends `mujic stop`; without a keyboard it only plays."""
import fcntl, os, pty, select, struct, subprocess, sys, tempfile, termios, time
exe = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else "_out/afsicli")
d = tempfile.mkdtemp(); home = os.path.join(d, "home"); os.makedirs(home + "/.afsic"); b = os.path.join(d, "bin"); os.makedirs(b)
song = os.path.join(d, "song.flac"); open(song, "w").write("x")
open(home + "/.afsic/library.tsv", "w").write("%s\tBlue Sky\tThe Band\tAlbum\t30\tflac\t1\n" % song)
log = os.path.join(d, "mujic.log")
open(os.path.join(b, "mujic"), "w").write('#!/bin/sh\necho "$MUJIC_DIR|$*" >> %s\n' % log); os.chmod(os.path.join(b, "mujic"), 0o755)
env = dict(os.environ, HOME=home, PATH=b + ":" + os.environ["PATH"], TERM="xterm-256color")
n = bad = 0
def check(what, ok, extra=""):
    global n, bad
    n += 1
    if not ok: bad += 1; print("FAIL", what, str(extra)[:300])
# without a keyboard: only plays
r = subprocess.run([exe, "play", "blue"], capture_output=True, text=True, env=env, stdin=subprocess.DEVNULL, timeout=20)
check("a script: exit 0, the title, no alternate screen", r.returncode == 0 and "Blue Sky" in r.stdout and "\x1b[?1049h" not in r.stdout, (r.returncode, r.stdout))
check("a script: mujic was asked to play in the background", "song.flac -b" in open(log).read().replace("play song.flac", "song.flac"), open(log).read())
# in a terminal
open(log, "w").write("")
pid, fd = pty.fork()
if pid == 0: os.execve(exe, [exe, "play", "blue"], env)
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 24, 80, 0, 0))
out = b""
def drain(t):
    global out
    end = time.time() + t
    while time.time() < end:
        r_, _, _ = select.select([fd], [], [], 0.05)
        if r_:
            try: out += os.read(fd, 65536)
            except OSError: return
drain(1.0); os.write(fd, b" "); drain(0.8); os.write(fd, b" "); drain(0.8); os.write(fd, b"q"); drain(1.0)
try: os.waitpid(pid, 0)
except OSError: pass
text = out.decode("utf-8", "replace")
check("a terminal: no alternate screen", "\x1b[?1049h" not in text, text[:200])
check("a terminal: the title and the time line", "Blue Sky" in text and "0:00" in text and "▶" in text, text[:300])
check("a terminal: a space shows the pause mark", "❚❚" in text, text[-300:])
lg = open(log).read()
check("a terminal: mujic got pause, resume, stop", "pause" in lg and "resume" in lg and "stop" in lg, lg)
if bad: print("afsicli inline: %d of %d failed" % (bad, n)); sys.exit(1)
print("afsicli inline: ok (%d checks)" % n)
