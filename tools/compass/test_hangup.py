# test_hangup.py COMPASS: the session dies while the program waits for the app (the app does not answer): the program must end, not hang (owner, 2026-12-19).
# The app here accepts a request and never answers; SIGHUP is ignored (as for a program started with nohup), so only the program itself can notice that the terminal is gone.
import os, pty, signal, socket, subprocess, sys, tempfile, threading, time
exe = sys.argv[1]
T = tempfile.mkdtemp()
path = os.path.join(T, "app.sock")
srv = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM); srv.bind(path); srv.listen(5)
conns = []
def serve():
    while True:
        try: c, _ = srv.accept()
        except OSError: return
        conns.append(c)                                              # held open, nothing is ever written
threading.Thread(target=serve, daemon=True).start()
pid, fd = pty.fork()
if pid == 0:
    signal.signal(signal.SIGHUP, signal.SIG_IGN)
    os.execve(exe, ["compass"], dict(os.environ, CMF_API=path, TERM="xterm"))
time.sleep(1.5)
os.close(fd)                                                         # the session dies
t0 = time.time(); ended = False
while time.time() - t0 < 5:
    p, st = os.waitpid(pid, os.WNOHANG)
    if p: ended = True; break
    time.sleep(0.1)
if not ended:
    os.kill(pid, signal.SIGKILL); os.waitpid(pid, 0)
print("compass hang-up test:", "ok (it ended in %.1f s)" % (time.time() - t0) if ended else "FAIL: it hangs when the terminal is gone")
sys.exit(0 if ended else 1)
