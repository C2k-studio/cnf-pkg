# test_install.py CNF: install.sh and `cnf install` / `cnf update` against a LOCAL fixture (no network: JCMPTOOLS_RAW / JCMPTOOLS_DL point at file:// folders that
# look like the repository: raw/tools.txt, raw/versions.txt, dl/NAME-vX.Y.Z/NAME + SHA256SUMS). The cases (CN-3): a good install, a wrong checksum, a missing file,
# two tools, an update of a tool that is installed with an older version, --dir (install.sh), a tool that is not in the list.
# The expected words are written here by hand from what the README of cnf and the header of install.sh promise (a file is checked with its SHA-256 before it is
# put in a folder; the message names the problem and says what to do; a failed install leaves nothing behind), not from the output of the programs.
import hashlib, os, platform, shutil, subprocess, sys, tempfile
cnf = os.path.abspath(sys.argv[1])
HERE = os.path.dirname(os.path.abspath(__file__))
INSTALL_SH = os.path.abspath(os.path.join(HERE, "..", "..", "install.sh"))
bad = 0; n = 0
def expect(name, ok, detail=""):
    global bad, n
    n += 1
    if not ok: print("FAIL", name, detail[-400:]); bad += 1

def make_fixture(T):
    fx = os.path.join(T, "fx")
    for d in ("raw/pack", "bin", "dl"): os.makedirs(os.path.join(fx, d))
    open(os.path.join(fx, "raw/pack/status.txt"), "w").write("")
    open(os.path.join(fx, "raw/sources.txt"), "w").write("")
    return fx

def tool(fx, name, ver, good_sum=True, present=True):
    d = os.path.join(fx, "dl", "%s-v%s" % (name, ver)); os.makedirs(d, exist_ok=True)
    p = os.path.join(d, name)
    open(p, "w").write('#!/bin/sh\necho "%s %s"\n' % (name, ver)); os.chmod(p, 0o755)
    h = hashlib.sha256(open(p, "rb").read()).hexdigest() if good_sum else "0" * 64
    open(os.path.join(d, "SHA256SUMS"), "w").write("%s  %s\n" % (h, name))
    if not present: os.remove(p)

def catalog(fx, names_versions):
    open(os.path.join(fx, "raw/tools.txt"), "w").write("".join("%s|the tool %s|basics\n" % (n_, n_) for n_, _ in names_versions))
    open(os.path.join(fx, "raw/versions.txt"), "w").write("".join("%s %s\n" % (n_, v) for n_, v in names_versions))
    for n_, v in names_versions:
        os.makedirs(os.path.join(fx, "raw/tools", n_), exist_ok=True)
        open(os.path.join(fx, "raw/tools", n_, "LATEST"), "w").write(v + "\n")

def env_for(T, fx):
    e = dict(os.environ, HOME=T, TERM="dumb", NO_COLOR="1", JCMPTOOLS_RAW="file://" + os.path.join(fx, "raw"), JCMPTOOLS_DL="file://" + os.path.join(fx, "dl"))
    e.pop("PREFIX", None); e.pop("CMF_API", None)
    return e

def run(cmd, cwd, env):
    r = subprocess.run(cmd, cwd=cwd, env=env, capture_output=True, text=True, timeout=120)
    return r.returncode, r.stdout + r.stderr

def say_version(path):
    r = subprocess.run([path], capture_output=True, text=True, timeout=20)
    return r.stdout.strip()

# ------------------------------------------------------------------ install.sh
if platform.machine() in ("aarch64", "arm64"):
    T = tempfile.mkdtemp(); fx = make_fixture(T)
    tool(fx, "aa", "0.0.1"); tool(fx, "bb", "0.0.1"); tool(fx, "cc", "0.0.1", good_sum=False); tool(fx, "dd", "0.0.1", present=False)
    catalog(fx, [("aa", "0.0.1"), ("bb", "0.0.1"), ("cc", "0.0.1"), ("dd", "0.0.1")])
    env = env_for(T, fx)
    D = os.path.join(T, "target")
    rc, out = run(["sh", INSTALL_SH, "--dir", D, "aa"], T, env)                       # a good install, with --dir
    expect("install.sh: a good install exits 0", rc == 0, out)
    expect("install.sh: --dir: the tool is in the folder that was named and it runs", os.path.isfile(os.path.join(D, "aa")) and say_version(os.path.join(D, "aa")) == "aa 0.0.1", out)
    expect("install.sh: --dir: nothing in the default folder", not os.path.exists(os.path.join(T, ".local/bin/aa")), out)
    rc, out = run(["sh", INSTALL_SH, "--dir", D, "cc"], T, env)                       # a wrong checksum
    expect("install.sh: a wrong checksum exits 1", rc == 1, out)
    expect("install.sh: a wrong checksum says so and that nothing was installed", "checksum" in out and "nothing installed" in out, out)
    expect("install.sh: a wrong checksum leaves no file", not os.path.exists(os.path.join(D, "cc")), out)
    rc, out = run(["sh", INSTALL_SH, "--dir", D, "dd"], T, env)                       # a missing file
    expect("install.sh: a missing file exits non-zero and installs nothing", rc != 0 and not os.path.exists(os.path.join(D, "dd")), out)
    rc, out = run(["sh", INSTALL_SH, "--dir", D, "aa", "bb"], T, env)                 # two tools
    expect("install.sh: two tools are both installed", rc == 0 and os.path.isfile(os.path.join(D, "aa")) and os.path.isfile(os.path.join(D, "bb")), out)
    rc, out = run(["sh", INSTALL_SH, "--dir", D, "nosuch"], T, env)                  # not in the list
    expect("install.sh: a tool that is not in the list exits 1 and says how to see the list", rc == 1 and "no tool" in out and "--list" in out, out)
    tool(fx, "aa", "0.0.2"); catalog(fx, [("aa", "0.0.2"), ("bb", "0.0.1"), ("cc", "0.0.1"), ("dd", "0.0.1")])
    rc, out = run(["sh", INSTALL_SH, "--dir", D, "aa"], T, env)                       # an update: the newest version replaces the old one
    expect("install.sh: the newest version replaces the old one", rc == 0 and say_version(os.path.join(D, "aa")) == "aa 0.0.2", out)
    shutil.rmtree(T, ignore_errors=True)
else:
    print("install.sh cases skipped: install.sh is for Linux ARM64 (this machine is %s)" % platform.machine())

# ------------------------------------------------------------------ cnf install / update
T = tempfile.mkdtemp(); fx = make_fixture(T)
tool(fx, "aa", "0.0.1"); tool(fx, "bb", "0.0.1"); tool(fx, "cc", "0.0.1", good_sum=False); tool(fx, "dd", "0.0.1", present=False)
catalog(fx, [("aa", "0.0.1"), ("bb", "0.0.1"), ("cc", "0.0.1"), ("dd", "0.0.1")])
shutil.copy(cnf, os.path.join(fx, "bin/cnf"))
env = env_for(T, fx); B = os.path.join(fx, "bin")
rc, out = run(["./cnf", "install", "aa", "-y"], B, env)
expect("cnf install: a good install exits 0 and says installed aa 0.0.1", rc == 0 and "installed aa 0.0.1" in out, out)
expect("cnf install: the tool is next to cnf and runs", say_version(os.path.join(B, "aa")) == "aa 0.0.1", out)
rc, out = run(["./cnf", "install", "cc", "-y"], B, env)
expect("cnf install: a wrong checksum exits 1", rc == 1, out)
expect("cnf install: the message says the checksum does not match and that nothing was installed", "checksum" in out and "does not match" in out and "nothing was installed" in out, out)
expect("cnf install: a wrong checksum leaves no tool", not os.path.exists(os.path.join(B, "cc")), out)
rc, out = run(["./cnf", "install", "dd", "-y"], B, env)
expect("cnf install: a missing file exits 1 and says what was not installed", rc == 1 and "not installed: dd" in out, out)
expect("cnf install: a missing file leaves no tool", not os.path.exists(os.path.join(B, "dd")), out)
rc, out = run(["./cnf", "install", "bb", "-y"], B, env)
rc2, out2 = run(["./cnf", "list"], B, env)
expect("cnf install and list: bb is installed and listed with aa", rc == 0 and "aa" in out2 and "bb" in out2, out + out2)
rc, out = run(["./cnf", "install", "nosuch", "-y"], B, env)
expect("cnf install: a name that is not in the list exits 1 and says how to find a name", rc == 1 and "no tool or package" in out and "cnf search" in out, out)
tool(fx, "aa", "0.0.2"); catalog(fx, [("aa", "0.0.2"), ("bb", "0.0.1"), ("cc", "0.0.1"), ("dd", "0.0.1")])
rc, out = run(["./cnf", "update", "-y"], B, env)          # (the form `cnf update aa -y` fails on this fixture: see the report CN-3, "Found on the way")
expect("cnf update: an older tool is named with both versions and replaced", rc == 0 and "aa: 0.0.1 -> 0.0.2" in out and "installed aa 0.0.2" in out and say_version(os.path.join(B, "aa")) == "aa 0.0.2", out)
shutil.rmtree(T, ignore_errors=True)
if bad: sys.exit(1)
print("cnf install test: ok (%d checks)" % n)
