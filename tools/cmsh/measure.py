# measure.py CMSH: the feature table of cmsh (CM-1): each case runs `CMSH -c SCRIPT` and compares stdout with the output that POSIX sh gives (written here by hand).
# Read only; no change to cmsh. Run: python3 tools/cmsh/measure.py PATH-OF-A-BUILT-CMSH
import subprocess, sys, os, tempfile
CM = sys.argv[1]
T = tempfile.mkdtemp()
cases = [  # (group, feature, script, expected stdout (written by hand from POSIX sh), note)
 ("scripting","echo and variable","x=5; echo $x","5\n"),
 ("scripting","$? of the last command","true; echo $?; false; echo $?","0\n1\n"),
 ("scripting","$$ is a number","echo $$ | grep -E '^[0-9]+$' >/dev/null && echo num","num\n"),
 ("scripting","$# and $@ in a function","f() { echo $#; }; f a b c","3\n"),
 ("scripting","function with local","f() { local v=in; echo $v; }; v=out; f; echo $v","in\nout\n"),
 ("scripting","case ... esac","case abc in a*) echo yes;; *) echo no;; esac","yes\n"),
 ("scripting","${var:-default}","unset q; echo ${q:-dflt}","dflt\n"),
 ("scripting","${var#prefix}","p=foobar; echo ${p#foo}","bar\n"),
 ("scripting","${var%suffix}","p=foobar; echo ${p%bar}","foo\n"),
 ("scripting","${#var} length","p=hello; echo ${#p}","5\n"),
 ("scripting","$(( )) arithmetic","echo $((2+3*4))","14\n"),
 ("scripting","$( ) command substitution","echo $(echo hi)","hi\n"),
 ("scripting","if / then / else","if [ 1 -eq 1 ]; then echo a; else echo b; fi","a\n"),
 ("scripting","for loop","for i in 1 2 3; do echo $i; done","1\n2\n3\n"),
 ("scripting","while loop","i=0; while [ $i -lt 3 ]; do echo $i; i=$((i+1)); done","0\n1\n2\n"),
 ("scripting","here-document","cat <<EOF\nline1\nEOF\n","line1\n"),
 ("scripting","trap EXIT","trap 'echo bye' EXIT; echo run","run\nbye\n"),
 ("scripting","set -e stops at a failure","set -e; false; echo not-reached; echo done","",),
 ("scripting","set -u: an unset variable is an error","set -u; echo $nope; echo after","",),
 ("scripting","set -x prints the command to stderr","set -x; echo hi 2>&1 | grep -c '+' ","1\n"),
 ("scripting","source a file with .",f"echo 'zz=7' > {T}/s.sh; . {T}/s.sh; echo $zz","7\n"),
 ("scripting","getopts","set -- -a -b x; while getopts ab: o; do echo $o; done","a\nb\n"),
 ("scripting","pipe and redirection","echo abc | cat > "+T+"/o.txt; cat "+T+"/o.txt","abc\n"),
 ("scripting","&& and ||","true && echo a; false || echo b","a\nb\n"),
 ("scripting","quotes and glob","touch "+T+"/g1 "+T+"/g2; cd "+T+"; echo g*","g1 g2\n"),
 ("comfort","alias","alias hi='echo HI'; hi","HI\n"),
 ("comfort","cd -","cd /tmp; cd "+T+"; cd - >/dev/null; pwd","/tmp\n"),
 ("comfort","pushd / popd","cd /tmp; pushd "+T+" >/dev/null; popd >/dev/null; pwd","/tmp\n"),
 ("comfort","type","type echo | grep -c echo","1\n"),
 ("comfort","command -v","command -v echo | grep -c echo","1\n"),
 ("jobs","background job with &, wait","sleep 0.2 & wait; echo done","done\n"),
 ("jobs","$! is the pid of the last background job","sleep 0.1 & echo $! | grep -E '^[0-9]+$' >/dev/null && echo num; wait","num\n"),
 ("jobs","jobs lists a job","sleep 1 & jobs | grep -c sleep; kill $!; wait","1\n"),
 ("history","history command exists","history >/dev/null 2>&1; echo $?","0\n"),
]
rows = []
for c in cases:
    g, name, script = c[0], c[1], c[2]
    want = c[3] if len(c) > 3 else ""
    try:
        r = subprocess.run([CM, "-c", script], capture_output=True, text=True, timeout=10, cwd=T, stdin=subprocess.DEVNULL)
        got, rc = r.stdout, r.returncode
    except subprocess.TimeoutExpired:
        got, rc = "(timeout)", None
    ok = got == want
    rows.append((g, name, "yes" if ok else "no", script.replace("\n","\\n")[:60], repr(want)[:30], repr(got)[:40], rc))
print("| group | feature | pass | the command | want | got | rc |")
print("|---|---|---|---|---|---|---|")
for r in rows: print("| %s | %s | **%s** | `%s` | %s | %s | %s |" % r)
tot = {}
for r in rows: tot.setdefault(r[0], [0, 0]); tot[r[0]][0 if r[2]=="yes" else 1] += 1
print()
for g, (y, n) in tot.items(): print("%s: %d of %d pass" % (g, y, y+n))
print("all: %d of %d pass" % (sum(1 for r in rows if r[2]=="yes"), len(rows)))
