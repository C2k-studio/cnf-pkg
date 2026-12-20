# test_unstall.py CNF: `cnf unstall authcli` asks about the vault (~/.authcli: the keys cannot be made again); -y does not delete it; at a terminal y deletes it, n keeps it
import os, pty, select, sys, tempfile, time, shutil
cnf = sys.argv[1]
bad = 0
def setup():
    T = tempfile.mkdtemp(); b = os.path.join(T, "bin"); os.makedirs(b)
    open(os.path.join(b, "authcli"), "w").write("#!/bin/sh\necho authcli 0.1.0\n"); os.chmod(os.path.join(b, "authcli"), 0o755)
    open(os.path.join(b, ".authcli.version"), "w").write("0.1.0\n")
    os.makedirs(os.path.join(T, ".authcli")); open(os.path.join(T, ".authcli", "vault"), "w").write("locked")
    shutil.copy(cnf, os.path.join(b, "cnf"))                      # cnf works in the folder where it is
    return T
def run(args, answer):
    T = setup()
    env = dict(os.environ, HOME=T, PREFIX=T, JC_PKG_ROOT=T); env.pop("CMF_API", None)
    pid, fd = pty.fork()
    if pid == 0: os.execve(os.path.join(T, "bin", "cnf"), ["cnf"] + args, env)
    out = b""; t = time.time(); sent = 0
    while time.time() - t < 20:
        r, _, _ = select.select([fd], [], [], 0.1)
        if r:
            try: d = os.read(fd, 65536)
            except OSError: break
            if not d: break
            out += d
        if sent < len(answer) and out.count(b"[y/n]") > sent: time.sleep(0.2); os.write(fd, answer[sent]); sent += 1
    kept = os.path.exists(os.path.join(T, ".authcli", "vault"))
    shutil.rmtree(T, ignore_errors=True)
    return out.decode("utf8", "replace"), kept
def expect(n, ok):
    global bad
    if not ok: print("FAIL", n); bad += 1
o, kept = run(["unstall", "authcli"], [b"y\n", b"n\n"]); expect("asks, n keeps the vault: " + o[-200:], kept and "[y/n]" in o and "keys in" in o)
o, kept = run(["unstall", "authcli"], [b"y\n", b"y\n"]); expect("asks, y deletes the vault: " + o[-200:], not kept)
o, kept = run(["unstall", "-y", "authcli"], [b"n\n"]); expect("-y still asks about the vault, n keeps it: " + o[-200:], kept and "-y does not delete" in o)
o, kept = run(["unstall", "-y", "authcli"], [b"y\n"]); expect("-y, then y at the question deletes it: " + o[-200:], not kept)
print("cnf unstall test:", "ok" if not bad else "FAIL"); sys.exit(1 if bad else 0)
