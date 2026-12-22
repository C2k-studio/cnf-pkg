# test_complete.py CNF: `cnf --complete` (the words for Tab). The rules are the owner's (2026-12-22), written here by hand: the guess looks only at names that EXIST; the installed
# tools come first, then the list that is here (.tools.look), the web list only with --web; the words are matched by their beginning; when nothing matches nothing is
# printed and the exit code is 1; a Tab on a flag offers the flags of that command.
import os, shutil, subprocess, sys, tempfile
cnf = os.path.abspath(sys.argv[1])
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "test_install.py")).read().split("# ------------------------------------------------------------------ install.sh")[0].replace("cnf = os.path.abspath(sys.argv[1])", "").replace("HERE = os.path.dirname(os.path.abspath(__file__))", "HERE = ''"))
T = tempfile.mkdtemp(); fx = make_fixture(T)
for n_ in ("aa", "bb"): tool(fx, n_, "0.0.1")
catalog(fx, [("aa", "0.0.1"), ("bb", "0.0.1"), ("cgweb", "0.0.1")])          # the list ON THE WEB has cgweb
shutil.copy(cnf, os.path.join(fx, "bin/cnf")); env = env_for(T, fx); B = os.path.join(fx, "bin")
run(["./cnf", "install", "aa", "-y"], B, env)                                  # aa is installed; bb is not
# the list that is HERE (what `cnf search` keeps): aa aab bb cgate cgx   (cgweb is only on the web)
open(os.path.join(B, ".tools.look"), "w").write("aa|first|basics\naab|first b|basics\nbb|second|basics\ncgate|downloads|net\ncgx|another|net\n")
def comp(*args):
    rc, out = run(["./cnf", "--complete"] + list(args), B, env)
    return rc, [l for l in out.split("\n") if l]
rc, o = comp("ins"); expect("a command: `ins` -> install", rc == 0 and o == ["install"], str(o))
rc, o = comp("install", "cg"); expect("a name: `install cg` -> the names here that start with cg, in order (cgate, cgx), no web name", rc == 0 and o == ["cgate", "cgx"], str(o))
rc, o = comp("install", "aa"); expect("installed first: `install aa` -> aa (installed) then aab (the list that is here)", rc == 0 and o == ["aa", "aab"], str(o))
rc, o = comp("install", "zzz"); expect("no match: nothing is printed and the exit code is 1", rc == 1 and o == [], str(o) + " rc=%s" % rc)
rc, o = comp("update", "a"); expect("update offers only what is installed: `update a` -> aa", rc == 0 and o == ["aa"], str(o))
rc, o = comp("unstall", "b"); expect("unstall: `b` matches nothing installed (bb is only in the list): nothing, exit 1", rc == 1 and o == [], str(o))
rc, o = comp("install", "--a"); expect("a flag: `install --a` -> --all", rc == 0 and o == ["--all"], str(o))
rc, o = comp("--web", "install", "cg"); expect("the web only when asked: `--web install cg` -> cgate cgx and then cgweb", rc == 0 and o == ["cgate", "cgx", "cgweb"], str(o))
rc, o = comp("nosuchcommand", "x"); expect("an unknown command offers nothing", rc == 1 and o == [], str(o))
rc, o = comp(""); expect("an empty word offers the commands (install is one)", rc == 0 and "install" in o and "update" in o, str(o))
shutil.rmtree(T, ignore_errors=True)
if bad: sys.exit(1)
print("cnf complete test: ok (%d checks)" % n)
