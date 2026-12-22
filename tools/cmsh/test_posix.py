# test_posix.py CMSH [BASH]: each script runs in `cmsh -c` and in bash (the real shell: the outside check) and the standard output and the exit code must be the same.
# The cases are the gaps found by CM-1 (measure.py) one by one; a gap that is fixed gets its cases here.
import subprocess, sys, os, tempfile, shutil
CM = os.path.abspath(sys.argv[1]); BASH = sys.argv[2] if len(sys.argv) > 2 else shutil.which('bash')
T = tempfile.mkdtemp()
os.makedirs(T + '/d1'); os.makedirs(T + '/d2')
cases = [
 # local and the positional parameters of a function
 ("local keeps the outer value", "f() { local v=in; echo $v; }; v=out; f; echo $v"),
 ("local without a value is empty", "f() { local v; echo \"[$v]\"; }; v=out; f; echo $v"),
 ("local of a name that was not set is unset again", "f() { local nv=1; }; f; echo \"[${nv-unset}]\""),
 ("local in a function that calls another", "g() { echo $x; }; f() { local x=inner; g; }; x=outer; f; g"),
 ("positional parameters come back after a function", "set -- a b; f() { echo $1 $#; }; f x y z; echo $1 $2 $#"),
 ("local twice in nested calls", "f() { local n=$1; if [ $1 -gt 0 ]; then f $(($1-1)); fi; echo $n; }; f 2"),
 ("a positional parameter inside $(( ))", "set -- 5; echo $(($1-1)) $(($1 - 1)) $(( $1 * 2 ))"),
 ("${x-d} only when x is not set", "unset q; e=; echo ${q-dflt} [${e-dflt}] ${e:-dflt}"),
 ("${x=d} assigns when x is not set", "unset q; echo ${q=five}; echo $q"),
 ("${x+d} only when x is set", "unset q; e=; echo [${q+yes}] [${e+yes}] [${e:+yes}]"),
 ("${x?msg} stops the script", "unset q; echo before; echo ${q?oops}; echo after"),
 ("${x:?msg} stops the script for an empty x", "q=; echo before; echo ${q:?oops}; echo after"),
 ("${x:?msg} passes a set x", "q=ok; echo ${q:?oops}"),
]
def STOPS(script): return '?oops' in script
def sh(shell, script):
    r = subprocess.run([shell, '-c', script], capture_output=True, text=True, cwd=T, timeout=20)
    return (r.returncode if not STOPS(script) else (r.returncode != 0), r.stdout)       # bash gives 127 and dash 2 for a stop by ${x?}: only "not zero" is compared
bad = 0
for name, script in cases:
    want = sh(BASH, script); got = sh(CM, script)
    if want != got:
        bad += 1; print('FAIL', name, '\n   script:', script, '\n   bash :', want, '\n   cmsh :', got)
if bad: print('cmsh posix test: %d of %d cases differ from bash' % (bad, len(cases))); sys.exit(1)
print('cmsh posix test: ok (%d cases, the same as bash)' % len(cases))
shutil.rmtree(T, True)
