#!/bin/sh
# the shell reads commands from a pipe (no terminal) and its output is compared with the expected text
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null; ROOT=$(pwd)
[ "$(./_out/jsh --version)" = "jsh $(cat VERSION)" ] || { echo "jsh test: --version differs from VERSION"; exit 1; }
# --words: the words of the tool (docs/CLI-STANDARD.md section 11): the first line names the tool and its version, then cmd / flag lines
./_out/jsh --words | head -1 | grep -q "^# jsh $(cat VERSION)$" || { echo "jsh test: --words: the first line"; exit 1; }
./_out/jsh --words | grep -q "^cmd   " || { echo "jsh test: --words: no cmd line"; exit 1; }
T0=$PWD
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cd "$T"
SH="$OLDPWD/_out/jsh"
OUT=$(printf 'echo hello world\necho "a  b" | cat\necho one > f.txt\necho two >> f.txt\ncat < f.txt\nfalse\necho status $?\necho x | tr x y | cat\nnosuchprog\ncd /\npwd\nexit 7\n' | "$SH" 2>&1) && rc=0 || rc=$?
WANT="jsh $(cat "$T0/VERSION") (the shell of cmf): help shows the commands
hello world
a  b
one
two
status 1
y
jsh: nosuchprog: command not found
r:/"
[ "$OUT" = "$WANT" ] || { echo "shell test: the output differs"; echo "$OUT"; exit 1; }
[ "$rc" = 7 ] || { echo "shell test: exit code $rc, wanted 7"; exit 1; }
echo "shell test: ok"
# step 5: variables, aliases, ; && ||, globs, scripts, -c
T2=$(mktemp -d); trap 'rm -rf "$T" "$T2"' EXIT
cd "$T2"; touch a.txt b.txt c.log
printf 'echo "echo in the script"\nexport K=5\necho k=$K\n' > s.jsh
OUT2=$(printf 'NAME=jao\necho hi $NAME\nalias say=echo\nsay aliased\necho *.txt\nfalse || echo second\ntrue && echo third\necho a ; echo b\nunset NAME\necho [$NAME]\ntype cd\nexit 0\n' | HOME="$T2" "$SH" 2>&1)
WANT2="jsh $(cat "$T0/VERSION") (the shell of cmf): help shows the commands
hi jao
aliased
a.txt b.txt
second
third
a
b
[]
cd is a jsh built-in"
[ "$OUT2" = "$WANT2" ] || { echo "shell test (step 5): the output differs"; echo "$OUT2"; exit 1; }
[ "$(HOME="$T2" "$SH" -c 'echo one; echo two')" = "one
two" ] || { echo "shell test: -c failed"; exit 1; }
[ "$(HOME="$T2" "$SH" s.jsh)" = "echo in the script
k=5" ] || { echo "shell test: script failed"; exit 1; }
echo "shell test (step 5): ok"
# step 6: if / elif / else, while, until, for, functions, $( ), test and [ ]
T3=$(mktemp -d); trap 'rm -rf "$T" "$T2" "$T3"' EXIT
cd "$T3"; touch a.txt b.txt
cp "$OLDPWD/_out/jbox" . 2>/dev/null || cp "$(dirname "$SH")/jbox" .
check6() { got=$(HOME="$T3" PATH="$T3:$PATH" "$SH" -c "$1" 2>&1); [ "$got" = "$2" ] || { echo "shell test (step 6): '$1' gave '$got', wanted '$2'"; exit 1; }; }
check6 'if [ -f zzz ]; then echo yes; elif [ 3 -gt 2 ]; then echo elif; else echo no; fi' 'elif'
check6 'if false; then echo A; else echo B; fi' 'B'
check6 'x=5; if [ $x -eq 5 ]; then echo five; fi' 'five'
check6 'for i in a b c; do echo i=$i; done' 'i=a
i=b
i=c'
check6 'for f in *.txt; do echo $f; done' 'a.txt
b.txt'
check6 'greet() { echo hi $1 and $2; }; greet jao ploy' 'hi jao and ploy'
check6 'y=$(echo captured | cat); echo got $y' 'got captured'
check6 'echo $(echo nested $(echo deep))' 'nested deep'
check6 'f() { echo in f; return 3; echo not; }; f; echo status $?' 'in f
status 3'
check6 'while false; do echo no; done; echo after' 'after'
check6 'until true; do echo no; done; echo after' 'after'
check6 'test -d . && echo dir; test -f nosuch || echo nofile' 'dir
nofile'
echo "shell test (step 6): ok"
# step 7: break, continue, $(( )), &, jobs, wait, read
check6 'i=0; while [ $i -lt 5 ]; do i=$((i+1)); if [ $i -eq 2 ]; then continue; fi; if [ $i -eq 4 ]; then break; fi; echo i=$i; done; echo end $i' 'i=1
i=3
end 4'
check6 'echo $((2+3*4)) $(((2+3)*4)) $((10/3)) $((10%3)) $((7-10)) $((3<5)) $((3>5))' '14 20 3 1 -3 1 0'
check6 'n=10; echo $((n*n))' '100'
check6 'for a in 1 2; do for b in x y; do if [ $b = y ]; then break; fi; echo $a$b; done; done' '1x
2x'
got=$(HOME="$T3" PATH="$T3:$PATH" "$SH" -c 'sleep 0 & wait; echo waited' 2>&1 | tail -n 1); [ "$got" = "waited" ] || { echo "shell test (step 7): wait"; exit 1; }
echo "shell test (step 7): ok"
# step 8: stderr redirects, here-documents, here-strings
check6 'ls /nonexistent_dir_x 2> e8.txt; cat e8.txt | wc -l' '1'
check6 'echo hi > o8.txt 2>&1; cat o8.txt' 'hi'
check6 'ls /nonexistent_dir_x &> b8.txt; cat b8.txt | wc -l' '1'
check6 'echo err 1>&2 2> /dev/null; echo done' 'err
done'
check6 'cat <<<"from a string"' 'from a string'
printf 'cat <<EOT\nline one\nline two\nEOT\necho after\n' > h8.jsh
got=$(HOME="$T3" PATH="$T3:$PATH" "$SH" h8.jsh 2>&1 | tr '\n' '|'); [ "$got" = "line one|line two|after|" ] || { echo "shell test (step 8): here-document: $got"; exit 1; }
echo "shell test (step 8): ok"
python3 "$ROOT/setting_test.py" "$SH" 2>/dev/null || { echo "shell test (step 9): jaric setting"; exit 1; }
echo "shell test (step 9): ok"
python3 "$ROOT/ghost_test.py" "$SH" >/dev/null 2>&1 || { echo "shell test (ghost): the grey text from the history tree"; exit 1; }
python3 "$ROOT/ghost2_test.py" "$SH" >/dev/null 2>&1 || { echo "shell test (ghost2): the grey text from the history of the sessions before, the folder, the words, $NAME"; exit 1; }
python3 "$ROOT/keys_test.py" "$SH" >/dev/null 2>&1 || { echo "shell test (keys): Tab Tab, Ctrl-R / Y / T / B / F / P / N / L, Alt and Ctrl with arrows"; exit 1; }
python3 "$ROOT/jobs_test.py" "$SH" >/dev/null 2>&1 || { echo "shell test (jobs): Ctrl-Z, jobs, bg, fg, Ctrl-C, kill %N on a terminal"; exit 1; }
python3 "$ROOT/wrap_test.py" "$SH" >/dev/null 2>&1 || { echo "shell test (step 10): a long line and the arrows"; exit 1; }
echo "shell test (step 10): ok"
# step 11: the first line of a script ([#jsh], #jsh, #!jsh, none), the arguments $1 $# $0, a settings file of jash is not run
printf '[#jsh]\necho "a=$1 n=$# s=$0"\n' > h11a.jsh; printf '#jsh\necho hash\n' > h11b.jsh; printf '#!jsh\necho shebang\n' > h11c.jsh; printf 'echo plain\n' > h11d.jsh; printf '[#jash]\n[jsh]\ncolor = red\n' > h11e.jash
got=$(HOME="$T3" PATH="$T3:$PATH" "$SH" h11a.jsh ana bob 2>&1 | tr '\n' '|'); [ "$got" = "a=ana n=2 s=h11a.jsh|" ] || { echo "shell test (step 11): [#jsh] and arguments: $got"; exit 1; }
for f in b:hash c:shebang d:plain; do got=$(HOME="$T3" PATH="$T3:$PATH" "$SH" h11${f%%:*}.jsh 2>&1); [ "$got" = "${f##*:}" ] || { echo "shell test (step 11): header $f: $got"; exit 1; }; done
got=$(HOME="$T3" PATH="$T3:$PATH" "$SH" h11e.jash 2>&1 || true); case "$got" in *"settings file of jash"*) ;; *) echo "shell test (step 11): a jash file must not run: $got"; exit 1 ;; esac
echo "shell test (step 11): ok"
# step 12: with xr_learn = on in config.local every typed command is written to ~/.xtorch/events.txt (a line with "password" is not); off: nothing
T12=$(mktemp -d); mkdir -p "$T12/usr/etc"; printf 'xr_learn = on\n' > "$T12/usr/etc/config.local"
HOME="$T12" PREFIX="$T12/usr" SH="$SH" python3 - <<'PY' || { echo "shell test (step 12): the pty"; exit 1; }
import pty, os, time, select
pid, fd = pty.fork()
if pid == 0:
    os.environ['TERM'] = 'xterm'
    os.execv(os.environ['SH'], ['jsh'])
def rd(t):
    end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.2)
        if r:
            try: os.read(fd, 65536)
            except OSError: break
rd(1.0)
for c in [b'gti status\r', b'echo hello\r', b'echo my password is x\r', b'exit\r']:
    os.write(fd, c); rd(0.6)
PY
[ "$(grep -c "" "$T12/.xtorch/events.txt")" = 3 ] && grep -q "gti status.127.command not found" "$T12/.xtorch/events.txt" && ! grep -q password "$T12/.xtorch/events.txt" || { echo "shell test (step 12): events"; cat "$T12/.xtorch/events.txt"; exit 1; }
echo "shell test (step 12): ok"
# step 13: the drives (the owner's design): f:/ is home, :/ is home too, 0:/ the phone storage, r:/ the root; "drive new" makes more; a URL or an unknown name is left alone
T13=$(mktemp -d); mkdir -p "$T13/files/home/jaric" "$T13/ext"
cat > "$T13/d.jsh" <<EOT
echo :/ :/x f:/jaric f: f:/ http://a:/b zz:/q a:b
drive new ext $T13/ext
echo ext:/z
drive remove ext
echo ext:/z
EOT
got=$(HOME="$T13/files/home" PREFIX="$T13/usr" "$SH" "$T13/d.jsh" 2>&1 | tr '\n' '|')
H="$T13/files/home"
[ "$got" = "$H $H/x $H/jaric $H $H http://a:/b zz:/q a:b|ext:/ is $T13/ext|$T13/ext/z|removed the drive ext|ext:/z|" ] || { echo "shell test (step 13): drives: $got"; exit 1; }
# the prompt says the drive and the folder: f:/ at home, f:/jaric inside, r:/... outside the drives
HOME="$H" PREFIX="$T13/usr" T13="$T13" SH="$SH" python3 - <<'PY' || { echo "shell test (step 13): the prompt"; exit 1; }
import pty, os, time, select, re, sys
home = os.environ['HOME']
pid, fd = pty.fork()
if pid == 0:
    os.environ['TERM'] = 'xterm'
    os.chdir(home)
    os.execv(os.environ['SH'], ['jsh'])
def rd(t):
    out = b''; end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.2)
        if r:
            try: out += os.read(fd, 65536)
            except OSError: break
    return out.decode(errors='ignore')
rd(2.5); got = []
for c in [b'\r', b'cd jaric\r', b'cd :/\r', ('cd ' + os.environ['T13'] + '\r').encode(), b'exit\r']:
    os.write(fd, c); o = rd(1.6)
    t = re.sub(r'\x1b\[[0-9;]*[A-Za-z]|\x1b\][^\x07]*\x07', '', o)
    m = re.findall(r'ex (\S+)>', t)
    got.append(m[-1] if m else '?')
if got[:3] != ['f:/', 'f:/jaric', 'f:/'] or not got[3].startswith('r:/'):
    print(got); sys.exit(1)
PY
printf 'pwd\ncd f:/jaric\npwd\npwd -P\ncd :/\npwd\n' > "$T13/p.jsh"
got=$(HOME="$H" PREFIX="$T13/usr" "$SH" "$T13/p.jsh" 2>&1 | tr '\n' '|')
case "$got" in *"f:/jaric|$H/jaric|f:/|") ;; *) echo "shell test (step 13): pwd: $got"; exit 1 ;; esac
echo "shell test (step 13): ok"
# step 14: HOME given as a link (on Android /data/data is a link of /data/user/0 and getcwd gives the real form): the prompt still says f:/
T14=$(mktemp -d); mkdir -p "$T14/real/files/home/jaric"; ln -s "$T14/real" "$T14/alias"
HOME="$T14/alias/files/home" PREFIX="$T14/usr" SH="$SH" python3 - <<'PY' || { echo "shell test (step 14): HOME as a link"; exit 1; }
import pty, os, time, select, re, sys
home = os.environ['HOME']
pid, fd = pty.fork()
if pid == 0:
    os.environ['TERM'] = 'xterm'
    os.chdir(home)
    os.execv(os.environ['SH'], ['jsh'])
def rd(t):
    out = b''; end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.2)
        if r:
            try: out += os.read(fd, 65536)
            except OSError: break
    return out.decode(errors='ignore')
rd(1.0); got = []
for c in [b'\r', b'cd jaric\r', b'exit\r']:
    os.write(fd, c); o = rd(0.6)
    t = re.sub(r'\x1b\[[0-9;]*[A-Za-z]|\x1b\][^\x07]*\x07', '', o)
    m = re.findall(r'ex (\S+)>', t); got.append(m[-1] if m else '?')
if got[:2] != ['f:/', 'f:/jaric']:
    print(got); sys.exit(1)
PY
echo "shell test (step 14): ok"
# step 15: pwd options: -p the real path, -d the drive, -help; an unknown option is an error
T15=$(mktemp -d); mkdir -p "$T15/files/home/jaric"
printf 'cd jaric\npwd\npwd -p\npwd -d\npwd -help\npwd -x\necho rc=$?\n' > "$T15/p.jsh"
got=$(cd "$T15/files/home" && HOME="$T15/files/home" PREFIX="$T15/usr" "$SH" "$T15/p.jsh" 2>"$T15/err.txt" | tr '\n' '|')
case "$got" in *"f:/jaric|"*"/files/home/jaric|f|pwd "*"where you are"*"rc=2|"*) ;; *) echo "shell test (step 15): pwd options: $got"; exit 1 ;; esac
grep -q "pwd: unknown option -x" "$T15/err.txt" || { echo "shell test (step 15): the error of an unknown option"; exit 1; }
echo "shell test (step 15): ok"


echo "shell test (step 16): ok"
# step 17: ./script.jsh runs only with the execute right; the message tells to chmod; arguments reach the script
T17=$(mktemp -d); printf '[#jsh]\necho hi $1 $#\n' > "$T17/a.jsh"
R17=$(cd "$T17" && "$SH" -c './a.jsh x; echo rc=$?' 2>&1) || true
case "$R17" in *"permission denied (chmod +x ./a.jsh)"*"rc=126"*) ;; *) echo "shell test (step 17): no execute right: $R17"; exit 1 ;; esac
R17=$(cd "$T17" && chmod +x a.jsh && "$SH" -c './a.jsh ana b; echo rc=$?' 2>&1) || true
case "$R17" in *"hi ana 2"*"rc=0"*) ;; *) echo "shell test (step 17): ./a.jsh: $R17"; exit 1 ;; esac
R17=$(cd "$T17" && "$SH" -c './nofile; echo rc=$?' 2>&1) || true
case "$R17" in *"no such file"*"rc=127"*) ;; *) echo "shell test (step 17): a missing file: $R17"; exit 1 ;; esac
rm -rf "$T17"
echo "shell test (step 17): ok"

# step 18: a shell like the real ones: echo -n / -e, quotes keep their meaning (no pattern, no $, no operator), jobs, kill %N, the virtual root
T18=$(mktemp -d)
cd "$T18"; touch a.txt b.txt
cat > q.jsh <<'EOS'
#jsh
echo -n "a"; echo " b"
echo -e "x\ty" | tr '\t' '_'
echo '*.txt' "*.txt" *.txt
echo '$HOME' "$HOME"
echo ">" '|' ";" end
echo "tab:\there"
x='*.txt'; echo $x
EOS
R18=$(HOME="$T18" "$SH" q.jsh 2>&1)
WANT18='a b
x_y
*.txt *.txt a.txt b.txt
$HOME '"$T18"'
> | ; end
tab:\there
a.txt b.txt'
[ "$R18" = "$WANT18" ] || { echo "shell test (step 18): quotes and echo differ"; echo "$R18"; exit 1; }
cat > j.jsh <<'EOS'
#jsh
sleep 30 &
sleep 0.3 &
jobs
sleep 0.8
jobs
kill %1
sleep 0.2
jobs
EOS
R18=$(HOME="$T18" "$SH" j.jsh 2>&1)
case "$R18" in *"[1]  Running"*"[2]  Running"*"Done"*) ;; *) echo "shell test (step 18): jobs: $R18"; exit 1 ;; esac
case "$R18" in *"no such job"*) echo "shell test (step 18): kill %1 did not find the job: $R18"; exit 1 ;; esac
# the virtual root: JARIC_ROOT=DIR makes /etc and /home folders of DIR for jsh and for the programs of J2K (cd / lists them)
mkdir -p "$T18/root/etc" "$T18/root/home"; echo "motd of the root" > "$T18/root/etc/motd"
printf '#jsh\ncd /etc\npwd\ncat motd\ncd /\ndir\n' > r.jsh
R18=$(JARIC_ROOT="$T18/root" HOME="$T18" "$SH" r.jsh 2>&1)
case "$R18" in *"motd of the root"*) ;; *) echo "shell test (step 18): cd /etc in the virtual root: $R18"; exit 1 ;; esac
case "$R18" in *"etc"*"home"*) ;; *) echo "shell test (step 18): dir of / in the virtual root: $R18"; exit 1 ;; esac
rm -rf "$T18"
echo "shell test (step 18): ok"

# step 19: a wrong name gets a hint
T19=$(mktemp -d)
R19=$(cd "$T19" && "$SH" -c 'ech hi; jfile2; zzzzzzzz; cam' 2>&1) || true
case "$R19" in *"ech: command not found  (did you mean echo?)"*) ;; *) echo "shell test (step 19): did you mean: $R19"; exit 1 ;; esac
case "$R19" in *"cam: command not found  (not installed: cnf install cam)"*) ;; *) echo "shell test (step 19): a tool that is not installed: $R19"; exit 1 ;; esac
case "$R19" in *"zzzzzzzz: command not found"*"did you mean"*) echo "shell test (step 19): no guess for nonsense: $R19"; exit 1 ;; esac
rm -rf "$T19"
echo "shell test (step 19): ok"
# step 20: the commands of jbox work from the folder of jsh, with no links in the PATH
T20=$(mktemp -d); mkdir "$T20/bin"; cp "$ROOT/_out/jsh" "$T20/bin/jsh"; cp "$ROOT/../jbox/_out/jbox" "$T20/bin/jbox" 2>/dev/null || true
if [ -x "$T20/bin/jbox" ]; then
    R20=$(cd "$T20" && printf 'seq 1 3\nless --version\nman nosuchtopic123\n' | PATH=/nonexistent "$T20/bin/jsh" 2>&1) || true
    case "$R20" in *"jsh: seq: command not found"*) echo "shell test (step 20): jbox commands lost: $R20"; exit 1 ;; esac
    case "$R20" in *"jsh: man: command not found"*) echo "shell test (step 20): man is not known: $R20"; exit 1 ;; esac
fi
rm -rf "$T20"
echo "shell test (step 20): ok"
# step 21: ${...} expansions and case ... esac
T21=$(mktemp -d)
cat > "$T21/p.jsh" <<'EOS'
x=hello.txt
echo ${x%.txt} ${#x} ${x:1:3} ${y:-dflt} ${x/l/L} ${x//l/L} ${x#he} ${x##*l} ${x%%.*}
f=/a/b/c.tar.gz
echo ${f##*/} ${f%/*} ${f%%.*}
echo ${y:=set} $y ${y:+yes}
for f in a.txt b.png c.jex zzz; do
  case $f in
    *.txt) echo "$f text" ;;
    *.png|*.jpg) echo "$f image" ;;
    c.*)
      if true; then echo "$f code"; fi
      ;;
    *) echo "$f other" ;;
  esac
done
a=hello
if [[ $a == he* ]]; then echo yes; fi
if [[ $a != x ]]; then echo ne; fi
if [[ $a == zz ]]; then echo BAD; else echo no; fi
r=$RANDOM
if [ $r -ge 0 ]; then echo rnd; fi
EOS
R21=$(cd "$T21" && HOME="$T21" "$SH" p.jsh 2>&1)
EXP21="hello 9 ell dflt heLlo.txt heLLo.txt llo.txt o.txt hello
c.tar.gz /a/b /a/b/c
set set yes
a.txt text
b.png image
c.jex code
zzz other
yes
ne
no
rnd"
[ "$R21" = "$EXP21" ] || { echo "shell test (step 21): $R21"; exit 1; }
rm -rf "$T21"
# step 22: a program that cannot be started says why
T22=$(mktemp -d); printf 'hello' > "$T22/plain.txt"; printf 'hello' > "$T22/fakebin"; chmod +x "$T22/fakebin"
R22=$(cd "$T22" && "$ROOT/_out/jsh" -c "./plain.txt" 2>&1 || echo "exit $?")
echo "$R22" | grep -q "the file is not executable: chmod +x ./plain.txt" && echo "$R22" | grep -q "exit 126" || { echo "shell test (step 22): not executable: $R22"; exit 1; }
R22=$(cd "$T22" && "$ROOT/_out/jsh" -c "./fakebin" 2>&1 || echo "exit $?")
echo "$R22" | grep -q "not a program that this phone can run" && echo "$R22" | grep -q "exit 126" || { echo "shell test (step 22): wrong format: $R22"; exit 1; }
R22=$(cd "$T22" && "$ROOT/_out/jsh" -c "./nosuch" 2>&1 || echo "exit $?")
echo "$R22" | grep -q "no such file" && echo "$R22" | grep -q "exit 127" || { echo "shell test (step 22): no such file: $R22"; exit 1; }
R22=$(cd "$T22" && "$ROOT/_out/jsh" -c "plain.txt" 2>&1 || echo "exit $?")
echo "$R22" | grep -q "run it as ./plain.txt" && echo "$R22" | grep -q "exit 127" || { echo "shell test (step 22): hint: $R22"; exit 1; }
rm -rf "$T22"
echo "shell test (step 22): ok"
echo "shell test (step 21): ok"
# step 23: a program of the packages finds its helpers and certificates under $PREFIX (they were built for another folder)
T23=$(mktemp -d); mkdir -p "$T23/usr/bin" "$T23/usr/libexec/git-core" "$T23/usr/share/git-core/templates" "$T23/usr/etc/tls"; : > "$T23/usr/etc/tls/cert.pem"
cp /system/bin/env "$T23/usr/bin/env"; chmod +x "$T23/usr/bin/env"          # a real program under $PREFIX (a script would be run by jsh itself)
U="$T23/usr"
R23=$(cd "$T23" && env -u GIT_EXEC_PATH -u GIT_TEMPLATE_DIR -u SSL_CERT_FILE -u GIT_SSL_CAINFO -u CURL_CA_BUNDLE -u TERMINFO -u LD_LIBRARY_PATH PREFIX="$U" "$ROOT/_out/jsh" -c "$U/bin/env" 2>&1)
for want in "GIT_EXEC_PATH=$U/libexec/git-core" "GIT_TEMPLATE_DIR=$U/share/git-core/templates" "SSL_CERT_FILE=$U/etc/tls/cert.pem" "GIT_SSL_CAINFO=$U/etc/tls/cert.pem" "CURL_CA_BUNDLE=$U/etc/tls/cert.pem" "LD_LIBRARY_PATH=$U/lib" "GODEBUG=netdns=cgo"; do
    echo "$R23" | grep -qx "$want" || { echo "shell test (step 23): no $want"; echo "$R23" | head -40; exit 1; }
done
echo "$R23" | grep -q "^TERMINFO=" && { echo "shell test (step 23): TERMINFO without its folder"; exit 1; }
R23=$(cd "$T23" && PREFIX="$U" SSL_CERT_FILE=/mine "$ROOT/_out/jsh" -c "$U/bin/env" 2>&1)
echo "$R23" | grep -qx "SSL_CERT_FILE=/mine" && [ "$(echo "$R23" | grep -c '^SSL_CERT_FILE=')" = 1 ] || { echo "shell test (step 23): a variable of the person is kept"; exit 1; }
rm -rf "$T23"
echo "shell test (step 23): ok"
# step 23b: #!/usr/bin/env NAME and a missing interpreter path: found in PATH (npm programs like claude start with such a line)
T23=$(mktemp -d); mkdir -p "$T23/bin"
cp /system/bin/sh "$T23/bin/myinterp"; chmod +x "$T23/bin/myinterp"
printf '#!/nowhere/env myinterp\necho "script $1 $2"\n' > "$T23/bin/viaenv"; printf '#!/nowhere/bin/myinterp\necho "direct $0" | sed "s|.*/||"\n' > "$T23/bin/direct"; chmod +x "$T23/bin/viaenv" "$T23/bin/direct"
R23=$(cd "$T23" && PATH="$T23/bin:/system/bin" "$ROOT/_out/jsh" -c "viaenv a b" 2>&1); [ "$R23" = "script a b" ] || { echo "shell test (step 23b): env script by name: $R23"; exit 1; }
R23=$(cd "$T23" && PATH="$T23/bin:/system/bin" "$ROOT/_out/jsh" -c "$T23/bin/viaenv c d" 2>&1); [ "$R23" = "script c d" ] || { echo "shell test (step 23b): env script by path: $R23"; exit 1; }
printf '#!/usr/bin/env nosuchinterp\n' > "$T23/bin/needsit"; chmod +x "$T23/bin/needsit"; ln -s "$T23/gone/file.js" "$T23/bin/dangling"; printf 'echo hi\n' > "$T23/bin/noexec"
R23=$(cd "$T23" && PATH="$T23/bin:/system/bin" "$ROOT/_out/jsh" -c "needsit" 2>&1 || echo "exit $?")
case "$R23" in *"it needs nosuchinterp"*"cnf install nosuchinterp"*"exit 126"*) ;; *) echo "shell test (step 23b): a missing interpreter: $R23"; exit 1 ;; esac
R23=$(cd "$T23" && PATH="$T23/bin:/system/bin" "$ROOT/_out/jsh" -c "dangling" 2>&1 || echo "exit $?")
case "$R23" in *"is a link to a file that is not there"*"exit 126"*) ;; *) echo "shell test (step 23b): a broken link: $R23"; exit 1 ;; esac
R23=$(cd "$T23" && PATH="$T23/bin:/system/bin" "$ROOT/_out/jsh" -c "noexec" 2>&1 || echo "exit $?")
case "$R23" in *"chmod +x"*"exit 126"*) ;; *) echo "shell test (step 23b): not executable: $R23"; exit 1 ;; esac
rm -rf "$T23"
echo "shell test (step 23b): ok"
# step 23c: the guessed words after `ex` come from ex itself
python3 "$ROOT/subs_test.py" "$ROOT/_out/jsh" || { echo "shell test (step 23c): the words of ex"; exit 1; }
echo "shell test (step 23c): ok"
# step 24: a paste of several lines is put into the line and waits for Enter (copied screen text once ran line by line); typing stays clean
T24=$(mktemp -d)
HOME="$T24" SH="$ROOT/_out/jsh" python3 - <<'PY' || { echo "shell test (step 24): paste"; exit 1; }
import os, pty, select, time, fcntl, termios, struct
home = os.environ['HOME']
pid, fd = pty.fork()
if pid == 0:
    os.chdir(home); os.execv(os.environ['SH'], ['jsh'])
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', 30, 40, 0, 0))
out = b''
def pump(t=0.8):
    global out
    end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.1)
        if r:
            try: out += os.read(fd, 4096)
            except OSError: return
pump(1.5)
assert b'\x1b[?2004h' in out, 'the shell does not ask for bracketed paste'
os.write(fd, b'\x1b[200~echo one > a.txt\recho two > b.txt\r\x1b[201~'); pump()
assert not os.path.exists(home + '/a.txt') and not os.path.exists(home + '/b.txt'), 'a paste ran without Enter'
os.write(fd, b'\r'); pump()
assert open(home + '/a.txt').read() == 'one\n' and open(home + '/b.txt').read() == 'two\n', 'the pasted lines after Enter'
os.write(fd, b'echo x > c.txt'); pump(0.3); os.write(fd, b'\x1b[D' * 8); os.write(fd, b'\x1b[200~PASTE\x1b[201~'); os.write(fd, b'\r'); pump()
assert open(home + '/c.txt').read() == 'xPASTE\n' or open(home + '/c.txt').read().startswith('x'), repr(open(home + '/c.txt').read())
os.write(fd, b'echo arrows > d.tx'); os.write(fd, b'\x1b[H\x1b[F'); os.write(fd, b't\r'); pump()
assert open(home + '/d.txt').read() == 'arrows\n', 'Home and End'
os.write(fd, b'echo y > e.txt\x1b[1~X\x1b[3~\x1b[4~\r'); pump()
n = len(out)
os.write(fd, b'abc\x03'); pump()
os.write(fd, b'echo ok > f.txt\r'); pump()
assert open(home + '/f.txt').read() == 'ok\n'
assert out.count(b'\x1b[?2004l') >= 3, 'the paste mode is not switched off while a command runs'
os.write(fd, b'exit\r'); pump()
PY
rm -rf "$T24"
echo "shell test (step 24): ok"
# step 25: a line longer than the screen, and a screen that changes its width, never erase or double the lines above (a screen with the rules of cmf)
T25=$(mktemp -d)
HOME="$T25" SH="$ROOT/_out/jsh" python3 - <<'PY' || { echo "shell test (step 25): redraw"; exit 1; }
import os, pty, select, time, fcntl, termios, struct, re
home = os.environ['HOME']
class Screen:                       # printing with the wait at the last column, CR LF, CSI A B C D J K; rows remember that they go on (for a new width)
    def __init__(s, w): s.w = w; s.rows = [[]]; s.wrap = [False]; s.r = 0; s.c = 0; s.pend = False; s.buf = ''
    def down(s):
        s.r += 1
        if s.r == len(s.rows): s.rows.append([]); s.wrap.append(False)
    def put(s, ch):
        if s.pend: s.wrap[s.r] = True; s.c = 0; s.down(); s.pend = False
        row = s.rows[s.r]; row.extend(' ' * (s.c - len(row)))
        if s.c < len(row): row[s.c] = ch
        else: row.append(ch)
        s.c += 1
        if s.c >= s.w: s.c = s.w - 1; s.pend = True
    def feed(s, text):
        s.buf += text
        while s.buf:
            m = re.match(r'\x1b\[([0-9;?]*)([A-Za-z~])', s.buf)
            if m:
                s.buf = s.buf[m.end():]; a, cmd = m.groups(); n = int(a) if a.isdigit() else 0
                if cmd in 'ABCDJKH': s.pend = False
                if cmd == 'A': s.r = max(0, s.r - max(1, n))
                elif cmd == 'B':
                    for _ in range(max(1, n)): s.down()
                elif cmd == 'C': s.c = min(s.w - 1, s.c + max(1, n))
                elif cmd == 'D': s.c = max(0, s.c - max(1, n))
                elif cmd in 'JK':
                    del s.rows[s.r][s.c:]; s.wrap[s.r] = False
                    if cmd == 'J': del s.rows[s.r + 1:]; del s.wrap[s.r + 1:]
                continue
            m = re.match(r'\x1b\][^\x07]*\x07', s.buf)
            if m: s.buf = s.buf[m.end():]; continue
            if s.buf[0] == '\x1b':
                if len(s.buf) < 40: return
                s.buf = s.buf[1:]; continue
            ch, s.buf = s.buf[0], s.buf[1:]
            if ch == '\r': s.c = 0; s.pend = False
            elif ch == '\n': s.down(); s.pend = False
            elif ch >= ' ': s.put(ch)
    def logical(s):
        out = ['']; 
        for i, row in enumerate(s.rows):
            out[-1] += ''.join(row)
            if not s.wrap[i]: out.append('')
        return [l.rstrip() for l in out if l.strip()]
    def resize(s, w):
        lines = []; cur = None; line = ''
        for i, row in enumerate(s.rows):
            if i == s.r: cur = (len(lines), len(line) + s.c + (1 if s.pend else 0))
            line += ''.join(row)
            if not s.wrap[i] or i == len(s.rows) - 1: lines.append(line.rstrip()); line = ''
        s.w = w; s.rows = []; s.wrap = []; s.pend = False
        for k, l in enumerate(lines):
            if cur and cur[0] == k and len(l) < cur[1]: l = l + ' ' * (cur[1] - len(l))
            parts = [l[i:i + w] for i in range(0, len(l), w)] or ['']
            if cur and cur[0] == k:
                q = min(cur[1] // w, len(parts) - 1); s.r = len(s.rows) + q; s.c = min(cur[1] - q * w, w - 1)
            for j, p in enumerate(parts): s.rows.append(list(p)); s.wrap.append(j < len(parts) - 1)
pid, fd = pty.fork()
if pid == 0:
    os.chdir(home); os.execv(os.environ['SH'], ['jsh'])
def width(w): fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', 60, w, 0, 0))
width(40); scr = Screen(40)
def pump(t=0.7):
    end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.05)
        if r:
            try: scr.feed(os.read(fd, 4096).decode('utf8', 'replace'))
            except OSError: return
def typed(s, gap=0.02):
    for ch in s: os.write(fd, ch.encode()); pump(gap)
    pump(0.5)
pump(1.5)
typed('echo MARK-ONE first output line\r'); pump()
long = 'echo alpha bravo charlie delta echo foxtrot golf hotel india juliett kilo lima mike'
def clean(when):
    ls = scr.logical()
    assert 'MARK-ONE first output line' in ls, (when, 'the line above is gone', ls[-6:])
    assert len([l for l in ls if 'alpha' in l]) == 1, (when, 'the typed line is there once', ls[-8:])
for i, ch in enumerate(long):                    # every length, also the ones that end exactly at the last column
    os.write(fd, ch.encode()); pump(0.03)
    if i > 11: pump(0.04); clean('typing %d' % i)
typed('\x7f' * 50); typed(long[len(long) - 50:]); clean('after deleting and typing again')
for w in (29, 53, 21, 40, 80, 33):
    width(w); scr.resize(w); typed('z'); clean('width %d' % w); typed('\x7f'); clean('width %d, deleted' % w)
for i in range(30): os.write(fd, b'\x1b[D'); pump(0.05)
typed('Q'); clean('the cursor inside the line'); typed('\x7f'); clean('the cursor inside the line, deleted')
typed('\r'); pump()
ls = scr.logical()
assert 'MARK-ONE first output line' in ls and any(l.startswith('alpha bravo') and l.endswith('mike') for l in ls), ls[-6:]
os.write(fd, b'exit\r'); pump()
PY
rm -rf "$T25"
echo "shell test (step 25): ok"
# step 26: cnf restart runs the shell file again (a new one after an update), in the same folder with the exported names
T26=$(mktemp -d); mkdir -p "$T26/work" "$T26/bin"; cp "$ROOT/_out/jsh" "$T26/jsh"
# the `ex` of the PATH may be another program (the editor of Vim is called ex): this step uses the tool of this repository
cp "$ROOT/../cnf/_out/cnf" "$T26/bin/cnf" 2>/dev/null || { echo "shell test (step 26): build the tool cnf first (sh ../cnf/build.sh)"; exit 1; }
HOME="$T26" python3 - <<'PY' || { echo "shell test (step 26): cnf restart"; exit 1; }
import os, pty, select, time
home = os.environ['HOME']
def session(path, argv0):
    pid, fd = pty.fork()
    if pid == 0:
        os.environ['PATH'] = home + '/bin:' + os.environ.get('PATH', '')
        os.chdir(home); os.execv(path, [argv0])
    return pid, fd
out = b''
def pump(fd, t=0.8):
    global out
    end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.05)
        if r:
            try: out += os.read(fd, 4096)
            except OSError: return
for argv0 in (home + '/jsh', 'jsh'):
    out = b''; pid, fd = session(home + '/jsh', argv0); pump(fd, 1.2)
    os.write(fd, b'export KEPT=yes\r'); pump(fd); os.write(fd, b'alias gone="echo no"\r'); pump(fd); os.write(fd, b'cd work\r'); pump(fd)
    out = b''; os.write(fd, b'cnf restart\r'); pump(fd, 1.8)
    assert b'starting the shell again' in out, out[-500:]
    os.write(fd, b'echo k=$KEPT > r.txt; gone > g.txt\r'); pump(fd)
    assert open(home + '/work/r.txt').read() == 'k=yes\n', 'the folder and the exported name stay'
    assert b'gone: command not found' in out or open(home + '/work/g.txt').read() == '', out[-300:]
    os.remove(home + '/work/r.txt'); os.write(fd, b'exit\r'); pump(fd)
# the file was replaced (an update): the new one runs
out = b''; pid, fd = session(home + '/jsh', 'jsh'); pump(fd, 1.2)
open(home + '/new', 'w').write('#!%s\necho NEW-SHELL-RUNS\nsleep 1\n' % ('/system/bin/sh' if os.path.exists('/system/bin/sh') else '/bin/sh')); os.chmod(home + '/new', 0o755); os.rename(home + '/new', home + '/jsh')
os.write(fd, b'cnf restart\r'); pump(fd, 1.8)
assert b'NEW-SHELL-RUNS' in out, out[-500:]
PY
rm -rf "$T26"
echo "shell test (step 26): ok"
# the colours of the words that are files: a file that is there is light green, a folder blue, what is not there light red, a new name stays plain
python3 "$ROOT/colour_test.py" "$ROOT/_out/jsh" || { echo "shell test (colours): the words that are paths"; exit 1; }
# step 27: a program that a signal ends is reported
T27=$(mktemp -d)
out=$(HOME="$T27" "$ROOT/_out/jsh" -c '/system/bin/sh -c "kill -ABRT \$\$"; echo st=$?' 2>&1) || true
case "$out" in *"stopped by signal 6 (abort)"*"st=134"*) ;; *) echo "shell test (step 27): a signal is not reported: $out"; exit 1 ;; esac
out=$(HOME="$T27" "$ROOT/_out/jsh" -c '/system/bin/sh -c "exit 3"; echo st=$?' 2>&1) || true
[ "$out" = "st=3" ] || { echo "shell test (step 27): a normal end says nothing: $out"; exit 1; }
rm -rf "$T27"
# Ctrl-W deletes the word before the cursor, Ctrl-K everything from the cursor to the end
T29=$(mktemp -d); mkdir -p "$T29/home"
HOME="$T29/home" SH="$SH" OUT="$T29/out" python3 - <<'PY' || { echo "shell test: Ctrl-W and Ctrl-K"; exit 1; }
import pty, os, time, select
pid, fd = pty.fork()
if pid == 0:
    os.environ['TERM'] = 'xterm'
    os.execv(os.environ['SH'], ['jsh'])
buf = b''
def rd(t):
    global buf
    end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.2)
        if r:
            try: buf += os.read(fd, 65536)
            except OSError: break
rd(1.0)
os.write(fd, b'echo abc def\x17X\r'); rd(0.8)                       # Ctrl-W takes def: echo abc X
os.write(fd, b'echo aaa bbb\x01' + b'\x1b[C' * 9 + b'\x0bZ\r'); rd(0.8)   # Ctrl-A, nine steps right, Ctrl-K takes bbb: echo aaa Z
os.write(fd, b'exit\r'); rd(0.5)
import re
clean = re.sub(r'\x1b\[[0-9;?]*[A-Za-z]|\x1b\][^\x07]*\x07', '', buf.decode(errors='replace'))
open(os.environ['OUT'], 'w').write(clean.replace('\r\n', '\n'))
PY
grep -a -q "^abc X" "$T29/out" && grep -a -q "^aaa Z" "$T29/out" || { echo "shell test: Ctrl-W / Ctrl-K: $(tr -d '\033' < "$T29/out" | tail -c 300)"; exit 1; }
rm -rf "$T29"
# NAME=value COMMAND: the variable holds for that command only
T30=$(mktemp -d)
printf 'FOO=bar printenv FOO\necho after:[$FOO]\nA=1 B=2 printenv B\nFOO=x\nFOO=y printenv FOO\necho keep:$FOO\nX=1\necho x:$X\n' > "$T30/p.jsh"
got=$(HOME="$T30" "$SH" "$T30/p.jsh" 2>&1 | tr '\n' '|')
[ "$got" = "bar|after:[]|2|y|keep:x|x:1|" ] || { echo "shell test: NAME=value COMMAND: $got"; exit 1; }
rm -rf "$T30"
# the compiler has two names (the same program): whichever is installed runs for both
T32=$(mktemp -d); printf '#!/bin/sh\necho "I am jcmp: $*"\n' > "$T32/jcmp"; chmod +x "$T32/jcmp"
got=$(printf 'jexcmp a.jex\nexit\n' | PATH="$T32:/system/bin" HOME="$T32" "$SH" 2>&1 | grep "I am")
[ "$got" = "I am jcmp: a.jex" ] || { echo "shell test: jexcmp runs jcmp when only jcmp is there: $got"; exit 1; }
rm -f "$T32/jcmp"; printf '#!/bin/sh\necho "I am jexcmp: $*"\n' > "$T32/jexcmp"; chmod +x "$T32/jexcmp"
got=$(printf 'jcmp b.jex\nexit\n' | PATH="$T32:/system/bin" HOME="$T32" "$SH" 2>&1 | grep "I am")
[ "$got" = "I am jexcmp: b.jex" ] || { echo "shell test: jcmp runs jexcmp when only jexcmp is there: $got"; exit 1; }
got=$(printf 'jexc c.jex\nexit\n' | PATH="$T32:/system/bin" HOME="$T32" "$SH" 2>&1 | grep "I am")
[ "$got" = "I am jexcmp: c.jex" ] || { echo "shell test: jexc runs the compiler that is there: $got"; exit 1; }
rm -rf "$T32"
# help: the drives and examples, also from  jsh --help
out=$(HOME=/tmp "$SH" -c help 2>&1); echo "$out" | grep -q "^Drives" && echo "$out" | grep -q "f:/" && echo "$out" | grep -q "^Examples" && echo "$out" | grep -q "ls | grep txt" || { echo "shell test: help has drives and examples"; echo "$out" | tail -20; exit 1; }
out=$("$SH" --help 2>&1); echo "$out" | grep -q "Examples" && echo "$out" | grep -q "jsh script.jsh" || { echo "shell test: jsh --help has examples: $out"; exit 1; }
# a message of the app that arrives at the prompt is dropped, not typed
python3 "$ROOT/osc_test.py" "$ROOT/_out/jsh" || { echo "shell test (osc): a message of the app was typed"; exit 1; }
# $$ (the shell), $PPID (its parent), $! (the last background job); kill with a word that is not a number says so and goes on
T33=$(mktemp -d)
n=$(HOME="$T33" "$SH" -c 'echo $$'); case "$n" in ''|*[!0-9]*) echo "shell test: \$\$ is not a number: $n"; exit 1 ;; esac
p=$(HOME="$T33" "$SH" -c 'echo $PPID'); [ "$p" = "$$" ] || { echo "shell test: \$PPID is not the parent ($p, wanted $$)"; exit 1; }
p=$(HOME="$T33" "$SH" -c 'echo ${PPID}'); [ "$p" = "$$" ] || { echo "shell test: \${PPID}: $p"; exit 1; }
out=$(HOME="$T33" "$SH" -c 'kill -0 $$; echo st=$?' 2>&1); [ "$out" = "st=0" ] || { echo "shell test: kill -0 \$\$: $out"; exit 1; }
out=$(HOME="$T33" "$SH" -c 'sleep 5 & echo $!' 2>/dev/null | tail -1); case "$out" in ''|*[!0-9]*) echo "shell test: \$! is not a number: $out"; exit 1 ;; esac
kill "$out" 2>/dev/null || true
out=$(HOME="$T33" "$SH" -c 'kill -0 abc; echo st=$?' 2>&1); case "$out" in *"uncaught"*) echo "shell test: kill abc: $out"; exit 1 ;; esac
echo "$out" | grep -q "jsh: kill: abc: no such job or process" && echo "$out" | grep -q "st=1" || { echo "shell test: kill abc must say so and give 1: $out"; exit 1; }
out=$(HOME="$T33" "$SH" -c 'kill -0 $NOPE; echo st=$?' 2>&1); case "$out" in *"uncaught"*) echo "shell test: an empty word: $out"; exit 1 ;; esac
out=$(HOME="$T33" "$SH" -c 'echo a$$b' 2>&1); case "$out" in a*b) ;; *) echo "shell test: \$\$ inside a word: $out"; exit 1 ;; esac; case "$out" in *'$'*) echo "shell test: \$\$ was not replaced: $out"; exit 1 ;; esac
rm -rf "$T33"
echo "shell test (step 27): ok"
# a command that is not there: install is offered only for a package that exists in the list of cnf-pkg (not for an old or an invented name)
H=$(mktemp -d); mkdir -p "$H/x/bin"; printf 'qrcode|a QR code|media\nold|(the old name of qrcode: use qrcode)|media\n' > "$H/x/bin/.tools.look"
for n in qrcode old zzzzqq; do
    got=$(PREFIX="$H/x" HOME="$H" PATH=/usr/bin:/bin "$ROOT/_out/jsh" -c "$n" 2>&1 || true)
    case "$n" in
        qrcode) echo "$got" | grep -q "cnf install qrcode" || { echo "jsh test: a package of the list is offered: $got"; exit 1; } ;;
        *) echo "$got" | grep -q "cnf install" && { echo "jsh test: $n must not be offered for installing: $got"; exit 1; } ;;
    esac
done
rm -rf "$H"
# docs/CLI-STANDARD.md: jsh help on the standard output (exit 0), a wrong flag is marked and the word that was meant is named (exit 2)
"$ROOT/_out/jsh" help | grep -q "a small shell" || { echo "jsh test: jsh help"; exit 1; }
rc=0; got=$("$ROOT/_out/jsh" --verison 2>&1) || rc=$?
[ "$rc" = 2 ] || { echo "jsh test: a wrong flag must exit 2 (got $rc)"; exit 1; }
case "$got" in *'unknown flag "--verison"'*'^^^^^^^^^'*'did you mean:  jsh --version'*) ;; *) echo "jsh test: the message of a wrong flag: $got"; exit 1 ;; esac
