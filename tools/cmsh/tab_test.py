# tab_test.py CMSH: Tab in a pty: the best guess is taken, a second Tab opens the menu, Enter takes the lit one, Esc gives the line back,
# a drive path (mydrv:/Do) is guessed; what is typed most comes first. Prints the failures; exit 1 when there is one.
import os, pty, re, select, sys, tempfile, time
cmsh = sys.argv[1]
T = tempfile.mkdtemp()
for d in ("Docs", "Documents", "Download/inner", "Pics"): os.makedirs(os.path.join(T, d))
open(os.path.join(T, ".cmsh_drives"), "w").write("mydrv " + T + "\n")
def run(typed, keys, history=None):
    if history is not None: open(os.path.join(T, ".cmsh_history"), "w").write("".join(T + "\t" + h + "\n" for h in history))
    env = dict(os.environ, HOME=T, TERM="xterm", COLUMNS="100", LINES="30")
    pid, fd = pty.fork()
    if pid == 0:
        os.chdir(T); os.execve(cmsh, ["cmsh"], env)
    def rd(t):
        out = b""; end = time.time() + t
        while time.time() < end:
            r, _, _ = select.select([fd], [], [], 0.1)
            if r:
                try: out += os.read(fd, 4096)
                except OSError: break
        return out
    rd(1.2)
    os.write(fd, typed.encode()); out = rd(0.5)
    for k in keys:
        os.write(fd, k.encode()); out = rd(0.5)
    os.write(fd, b"\x03exit\r")
    txt = re.sub(rb"\x1b\[[0-9;?]*[A-Za-z]|\x1b\][^\x07]*\x07", b"", out).decode("utf8", "replace")
    last = txt.split("\r")
    last = [x for x in last if x.strip()]
    return last[-1] if last else ""
bad = 0
def expect(name, got, want):
    global bad
    if want not in got: print("FAIL", name, "got", repr(got), "want", repr(want)); bad += 1
expect("Tab takes the best guess", run("cd D", ["\t"]), "cd Docs/")
expect("a second Tab opens the menu", run("cd D", ["\t", "\t"]), "cd Documents/")
expect("Enter takes the lit one and does not run", run("cd D", ["\t", "\t", "\r"]), "cd Documents/")
expect("Esc gives the typed line back", run("cd D", ["\t", "\t", "\x1b", "x"]), "cd Dx")
expect("a drive path is guessed", run("cp mydrv:/Down", []), "cp mydrv:/Download/")
expect("a drive path after Tab", run("cd mydrv:/Download/in", ["\t"]), "cd mydrv:/Download/inner/")
expect("what is typed most comes first", run("cd D", ["\t"], ["cd Download", "cd Download", "ls Docs"]), "cd Download")
# the menu is ordered by use: Download (typed twice) first, then the others by name
expect("the menu goes in the order of use", run("cd D", ["\t", "\t"], ["cd Download", "cd Download", "ls Docs"]), "cd Docs/")
sys.exit(1 if bad else 0)
