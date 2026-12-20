# tab_test.py CMSH: Tab in a pty: the best guess is taken, a second Tab opens the menu, Enter takes the lit one, Esc gives the line back,
# a drive path (mydrv:/Do) is guessed; what is typed most comes first. Prints the failures; exit 1 when there is one.
import os, pty, re, select, sys, tempfile, time
cmsh = sys.argv[1]
T = tempfile.mkdtemp()
for d in ("Docs", "Documents", "Download/inner", "Pics"): os.makedirs(os.path.join(T, d))
open(os.path.join(T, ".cmsh_drives"), "w").write("mydrv " + T + "\n")
# a tool with words (design 46): Tab after "cnf " offers its commands and its flags
os.makedirs(os.path.join(T, "bin"))
fake = os.path.join(T, "bin", "cnf")
open(fake, "w").write("#!/bin/sh\nif [ \"$1\" = \"--words\" ]; then printf '# cnf 0\\ncmd   install   get\\ncmd   upgrade   bring up to date\\nflag  install --all -a   every tool\\nflag  -q   quiet\\n'; fi\n")
os.chmod(fake, 0o755)
ALL = ""
ACC = b""
def run(typed, keys, history=None):
    global ALL, ACC
    ACC = b""
    if history is not None: open(os.path.join(T, ".cmsh_history"), "w").write("".join(T + "\t" + h + "\n" for h in history))
    env = dict(os.environ, HOME=T, TERM="xterm", COLUMNS="100", LINES="30", PATH=os.path.join(T, "bin") + ":" + os.environ.get("PATH", ""))
    pid, fd = pty.fork()
    if pid == 0:
        os.chdir(T); os.execve(cmsh, ["cmsh"], env)
    def rd(t):
        out = b""; end = time.time() + t
        while time.time() < end:
            r, _, _ = select.select([fd], [], [], 0.1)
            if r:
                try:
                    d = os.read(fd, 4096)
                    out += d
                    global ACC
                    ACC += d
                except OSError: break
        return out
    rd(1.2)
    os.write(fd, typed.encode()); out = rd(0.5)
    for k in keys:
        os.write(fd, k.encode()); out = rd(0.5)
    os.write(fd, b"\x03exit\r")
    txt = re.sub(rb"\x1b\[[0-9;?]*[A-Za-z]|\x1b\][^\x07]*\x07", b"", out).decode("utf8", "replace")
    ALL = re.sub(rb"\x1b\[[0-9;?]*[A-Za-z]|\x1b\][^\x07]*\x07", b"", ACC).decode("utf8", "replace")
    last = txt.split("\r")
    last = [x for x in last if x.strip()]
    return last[-1] if last else ""
# a tool that has no --words and says so on its error output: typing its name must not show that on the screen (owner: `exai --words` appeared while only typing)
nowords = os.path.join(T, "bin", "nowords")
open(nowords, "w").write("#!/bin/sh\necho \"nowords: unknown command $1\" >&2\nexit 2\n")
os.chmod(nowords, 0o755)
open(os.path.join(T, "bin", ".nowords.version"), "w").write("1.0.0\n")          # the mark of a tool that cnf installed: the shell asks it for its words
bad = 0
def expect(name, got, want):
    global bad
    if want not in got: print("FAIL", name, "got", repr(got), "want", repr(want)); bad += 1
run("nowords ", ["--wo"])
if "unknown command" in ALL: print("FAIL the error of a tool without --words was shown while typing:", repr(ALL[-200:])); bad += 1
expect("Tab takes the best guess", run("cd D", ["\t"]), "cd Docs/")
expect("a second Tab opens the menu", run("cd D", ["\t", "\t"]), "cd Documents/")
expect("Enter takes the lit one and does not run", run("cd D", ["\t", "\t", "\r"]), "cd Documents/")
expect("Esc gives the typed line back", run("cd D", ["\t", "\t", "\x1b", "x"]), "cd Dx")
expect("a drive path is guessed", run("cp mydrv:/Down", []), "cp mydrv:/Download/")
expect("a drive path after Tab", run("cd mydrv:/Download/in", ["\t"]), "cd mydrv:/Download/inner/")
expect("what is typed most comes first", run("cd D", ["\t"], ["cd Download", "cd Download", "ls Docs"]), "cd Download")
# the menu is ordered by use: Download (typed twice) first, then the others by name
expect("the menu goes in the order of use", run("cd D", ["\t", "\t"], ["cd Download", "cd Download", "ls Docs"]), "cd Docs/")
expect("Tab after cnf and a space offers the command (upgrade)", run("cnf up", ["\t"]), "cnf upgrade")
# Tab takes the grey text: the same thing the person sees
r3 = run("cd Download/i", ["\t", "#"], ["cd Download/inner_gone"])
expect("a word of the history whose folder is gone is not offered", r3, "cd Download/inner/#")
if "gone" in r3: print("FAIL an old name that is not there was offered:", repr(r3)); bad += 1
r1 = run("cnf ins", ["\t", "#"], ["cnf install clang"])
expect("Tab takes one word of the history guess", r1, "cnf install#")
if "clang" in r1: print("FAIL the guess showed the whole old line, not one word:", repr(r1)); bad += 1
r2 = run("cg", ["\t", "#"], ["cgate https://example.com/a"])
expect("cg then Tab gives cgate first (one step)", r2, "cgate#")
if "https" in r2: print("FAIL the first step took the old address too:", repr(r2)); bad += 1
expect("Tab takes the grey text after a space", run("cnf install ", ["\t"], ["cnf install clang"]), "cnf install clang")
expect("Tab after cnf and a space with nothing typed takes a command", run("cnf ", ["\t"]), "cnf install")
expect("Tab on a flag of a command", run("cnf install --a", ["\t"]), "cnf install --all")
expect("Tab on a flag of every command", run("cnf install -", ["\t", "\t"]), "-q")
sys.exit(1 if bad else 0)
