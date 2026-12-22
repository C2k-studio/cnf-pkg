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
 ("cd - goes back and says where", "cd d1; cd ../d2; cd -; pwd -P; cd -; pwd -P"),
 ("OLDPWD after cd", "cd d1; cd ..; echo ${OLDPWD##*/}"),
 ("cd - with no OLDPWD", "unset OLDPWD; cd - 2>/dev/null; echo $?"),
 ("pushd and popd", "pushd d1 >/dev/null; pushd ../d2 >/dev/null; pwd -P; popd >/dev/null; pwd -P; popd >/dev/null; pwd -P"),
 ("pushd prints the stack", "pushd d1; pushd ../d2; dirs; popd; popd"),
 ("popd with an empty stack is an error", "popd 2>/dev/null; echo $?"),
 ("pushd of a folder that is not there", "pushd nosuch 2>/dev/null; echo $?; pwd -P"),
 ("type of a builtin", "type echo"),
 ("type of a program", "type cat"),
 ("type of a name that is not there", "type nosuchcmd_zz 2>/dev/null; echo $?"),
 ("command -v of a builtin, a program, nothing", "command -v echo; command -v cat; command -v nosuchcmd_zz; echo $?"),
 ("command -v of a function", "f() { :; }; command -v f"),
 ("set -e stops at a failure", "set -e; echo a; false; echo not-reached"),
 ("set -e does not stop in a condition", "set -e; if false; then echo no; fi; echo still; while false; do :; done; echo still2"),
 ("set -e does not stop before && and ||", "set -e; false && echo no; false || echo yes; echo end"),
 ("set -e stops at the last command of a list", "set -e; true && false; echo not-reached"),
 ("set -e and a negated command", "set -e; ! true; echo still"),
 ("set -e in a function stops the script", "set -e; f() { false; echo in-f; }; f; echo not-reached"),
 ("set +e turns it off", "set -e; set +e; false; echo still"),
 ("set -u an unset variable ends the script", "set -u; echo before; echo $nope; echo after"),
 ("set -u of a ${name}", "set -u; echo ${nope2}; echo after"),
 ("set -u allows a set variable and a default", "set -u; a=1; echo $a ${nope3:-d} ${nope4-d}"),
 ("set -u of an unset positional parameter", "set -u; echo $1; echo after"),
 ("set -x shows commands on stderr", "set -x; echo hi 2>&1"),
 ("the commands shown by set -x (stderr too)", "#err \nset -x; echo hi; x=5; echo $x"),
 ("set -eu together", "set -eu; echo go; echo $zz; echo after"),
 ("trap EXIT runs at the end", "trap 'echo bye' EXIT; echo run"),
 ("trap EXIT runs after exit", "trap 'echo bye' EXIT; echo run; exit 3; echo no"),
 ("trap 0 is EXIT", "trap 'echo zero' 0; echo run"),
 ("trap - EXIT takes it away", "trap 'echo bye' EXIT; trap - EXIT; echo run"),
 ("trap EXIT keeps the status of the script", "trap 'echo bye' EXIT; false"),
 ("the last trap wins", "trap 'echo one' EXIT; trap 'echo two' EXIT; echo run"),
 ("getopts a flag and a value", "set -- -a -b x file; while getopts ab: o; do echo \"$o ${OPTARG-none}\"; done; echo $OPTIND"),
 ("getopts a bundle", "set -- -abx rest; while getopts abx o; do echo $o; done; echo $OPTIND"),
 ("getopts the value in the same word", "set -- -bvalue; while getopts ab: o; do echo \"$o $OPTARG\"; done; echo $OPTIND"),
 ("getopts stops at --", "set -- -a -- -b; while getopts ab o; do echo $o; done; echo $OPTIND"),
 ("getopts stops at the first word that is not an option", "set -- -a file -b; while getopts ab o; do echo $o; done; echo $OPTIND"),
 ("getopts an unknown option, silent mode", "set -- -z; while getopts :ab o; do echo \"$o $OPTARG\"; done"),
 ("getopts a missing value, silent mode", "set -- -b; while getopts :ab: o; do echo \"$o $OPTARG\"; done"),
 ("getopts an unknown option names ? in the loop", "set -- -z; while getopts ab o 2>/dev/null; do echo $o; done"),
 ("getopts with the words given", "while getopts ab: o -a -b val; do echo \"$o ${OPTARG-none}\"; done"),
 ("getopts in a function with OPTIND reset", "f() { OPTIND=1; while getopts n: o; do echo \"$o=$OPTARG\"; done; }; f -n 1; f -n 2"),
 ("a builtin in a pipeline: type", "type echo | cat"),
 ("a builtin in a pipeline: command -v", "command -v echo | cat"),
 ("a builtin in a pipeline: alias", "alias ab=cd; alias | grep -c ab"),
 ("a builtin in a pipeline: export", "export ZQ=1; export | grep -c ZQ"),
 ("a builtin in a pipeline does not change the shell", "x=1; set -- a | cat; echo $1; export YQ=2 | cat; echo ${YQ-unset}"),
 ("a background job, wait, no job line in -c", "sleep 0.2 & wait; echo done"),
 ("$! is a number", "sleep 0.1 & echo $! | grep -E '^[0-9]+$' >/dev/null && echo num; wait"),
 ("jobs lists a job", "sleep 1 & jobs | grep -c sleep; kill $!; wait; echo ok"),
 ("an unquoted $x is cut into words, a quoted one is not", "x='a b'; for w in $x; do echo [$w]; done; for w in \"$x\"; do echo [$w]; done"),
 ("\"$@\" keeps each parameter, $* cuts them", "set -- a 'b c' d; for w in \"$@\"; do echo [$w]; done; for w in $*; do echo [$w]; done; echo \"$*\""),
 ("$(cmd) with new lines is cut into words", "echo $(echo a; echo b); echo \"$(echo a; echo b)\""),
 ("an empty unquoted variable is no word", "e=; set -- $e x; echo $#; set -- \"$e\" x; echo $#"),
 ("a quoted star is not a pattern", "x='*'; echo \"$x\"; echo '*'; echo \"*\""),
 ("a function gets the words of $x", "f() { echo $#; }; x='a b c'; f $x; f \"$x\"; f"),
 ("more than 9 parameters", "set -- 1 2 3 4 5 6 7 8 9 10 11; echo $# ${11}; shift 3; echo $# $1"),
 ("${#} the number of parameters", "echo ${#}; set -- a b c; echo ${#}"),
 ("a function passes \"$@\" on", "g() { echo $#; for a in \"$@\"; do echo [$a]; done; }; f() { g \"$@\"; }; f 'x y' z"),
 ("a variable with spaces as an argument of a program", "d='a  b'; printf '[%s]' $d; echo; printf '[%s]' \"$d\"; echo"),
]
def STOPS(script): return '?oops' in script or 'set -u' in script or 'set -eu' in script or 'set -e' in script        # the code of a stop differs (bash 1 or 127, dash 2): only 'not zero' is compared
def sh(shell, script):
    r = subprocess.run([shell, '-c', script], stdout=subprocess.PIPE, stderr=subprocess.STDOUT if script.startswith('#err ') else subprocess.PIPE, text=True, cwd=T, timeout=20)       # a script that starts with #err compares the error output too
    return (r.returncode if not STOPS(script) else (r.returncode != 0), r.stdout)       # bash gives 127 and dash 2 for a stop by ${x?}: only "not zero" is compared
bad = 0
for name, script in cases:
    want = sh(BASH, script); got = sh(CM, script)
    if want != got:
        bad += 1; print('FAIL', name, '\n   script:', script, '\n   bash :', want, '\n   cmsh :', got)
if bad: print('cmsh posix test: %d of %d cases differ from bash' % (bad, len(cases))); sys.exit(1)
print('cmsh posix test: ok (%d cases, the same as bash)' % len(cases))
shutil.rmtree(T, True)
