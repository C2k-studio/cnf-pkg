# test_bugs.py CNF: `cnf scanbug` tests the installed tools (a good one and a bad one, made here), writes the log, exits 1 when a tool failed; `cnf report` writes the report and sends nothing;
# `cnf search` then shows the bad tool with BUG (the state of the dot of the radar)
import os, subprocess, sys, tempfile
cnf = sys.argv[1]
T = tempfile.mkdtemp()
b = os.path.join(T, "bin"); os.makedirs(b)
def tool(name, body):
    p = os.path.join(b, name); open(p, "w").write("#!/bin/sh\n" + body); os.chmod(p, 0o755)
    open(os.path.join(b, "." + name + ".version"), "w").write("1.0.0\n")
tool("goodtool", 'case "$1" in --version) echo "goodtool 1.0.0";; *) echo ok;; esac\n')
tool("badtool", 'case "$1" in --version) echo "badtool 1.0.0";; --words) echo "panic: the String is null"; exit 134;; *) echo ok;; esac\n')
fx = os.path.join(T, "raw"); os.makedirs(fx)
open(os.path.join(fx, "tools.txt"), "w").write("goodtool|a good test tool|basics\nbadtool|a bad test tool|basics\n")
open(os.path.join(fx, "versions.txt"), "w").write("goodtool 1.0.0\nbadtool 1.0.0\n")
env = dict(os.environ, HOME=T, PREFIX=T, JCMPTOOLS_RAW="file://" + fx, TERM="dumb")
env.pop("CMF_API", None)
bad = 0
def expect(name, ok):
    global bad
    if not ok: print("FAIL", name); bad += 1
r = subprocess.run([cnf, "scanbug"], env=env, capture_output=True, text=True, timeout=120, stdin=subprocess.DEVNULL)
expect("scanbug exits 1 when a tool failed (rc %d)" % r.returncode, r.returncode == 1)
expect("the bad tool is told BUG", "BUG   badtool" in r.stdout)
expect("the good tool is told ok", "ok    goodtool" in r.stdout)
log = open(os.path.join(T, ".local/share/cnf/bugs.log")).read() if os.path.exists(os.path.join(T, ".local/share/cnf/bugs.log")) else ""
expect("the log has the failed check of the bad tool", "|badtool|1.0.0|words|fail|" in log)
expect("the log has the passed checks of the good tool", "|goodtool|1.0.0|version|ok|" in log and "|goodtool|1.0.0|help|ok|" in log)
r2 = subprocess.run([cnf, "scanbug", "goodtool"], env=env, capture_output=True, text=True, timeout=60, stdin=subprocess.DEVNULL)
expect("scanbug of one good tool exits 0", r2.returncode == 0)
r3 = subprocess.run([cnf, "report", "goodtool", "it", "says", "hello", "twice"], env=env, capture_output=True, text=True, timeout=30, stdin=subprocess.DEVNULL)
expect("report prints the text of an issue and says nothing was sent", r3.returncode == 0 and "nothing was sent" in r3.stdout and "gh issue create" in r3.stdout)
log = open(os.path.join(T, ".local/share/cnf/bugs.log")).read()
expect("the report is in the log", "|goodtool|1.0.0|report|open|it says hello twice" in log)
r4 = subprocess.run([cnf, "search", "tool"], env=env, capture_output=True, text=True, timeout=60, stdin=subprocess.DEVNULL)
expect("search tells a tool with a failed check bug", "badtool" in r4.stdout and "[bug: words: --words crashes]" in r4.stdout)
expect("search tells a reported tool bug too", "[bug: reported: it says hello twice]" in r4.stdout)
print("cnf bugs test:", "ok" if not bad else "FAIL")
if bad: print(r.stdout[-400:], r4.stdout[-400:])
sys.exit(1 if bad else 0)
