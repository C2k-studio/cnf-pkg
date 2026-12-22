#!/bin/sh
# the small commands of Jaric: each result is compared with the expected text
set -eu
PY=$(command -v python3)          # a later test changes PATH
cd "$(dirname "$0")"; ROOT_DIR="$PWD"; sh build.sh >/dev/null
"$PWD/_out/jbox" --help 2>&1 | grep -q "examples" || { echo "jbox test: --help has examples"; exit 1; }
[ "$(./_out/jbox --version)" = "jbox $(cat VERSION)" ] || { echo "jbox test: --version differs from VERSION"; exit 1; }
# --words: the words of the tool (docs/CLI-STANDARD.md section 11): the first line names the tool and its version, then cmd / flag lines
./_out/jbox --words | head -1 | grep -q "^# jbox $(cat VERSION)$" || { echo "jbox test: --words: the first line"; exit 1; }
./_out/jbox --words | grep -q "^cmd   " || { echo "jbox test: --words: no cmd line"; exit 1; }
J="$PWD/_out/jbox"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cd "$T"
printf 'one\ntwo\nthree\nfour\n' > f.txt
check() { [ "$1" = "$2" ] || { echo "jbox test: $3"; echo "got:    $1"; echo "wanted: $2"; exit 1; }; }
check "$("$J" head -n 2 f.txt)" "one
two" head
check "$("$J" tail -n 1 f.txt)" "four" tail
check "$("$J" wc f.txt)" "4 4 19 f.txt" wc
check "$("$J" grep -n o f.txt)" "1:one
2:two
4:four" grep
check "$("$J" grep -v o f.txt)" "three" grep-v
check "$(printf 'b\na\nb\n' | "$J" sort | "$J" uniq)" "a
b" sort-uniq
check "$("$J" seq 3)" "1
2
3" seq
"$J" mkdir -p d/e; "$J" touch d/x; "$J" cp f.txt d/g.txt; "$J" mv d/g.txt d/h.txt
check "$("$J" dir d)" "e/
h.txt
x" dir
"$J" rm d/h.txt d/x; "$J" rmdir d/e d
check "$("$J" dir)" "f.txt" dir-after
check "$("$J" basename /x/y.txt)" "y.txt" basename
check "$(echo hi | "$J" tee out.txt; "$J" cat out.txt)" "hi
hi" tee
"$J" false && { echo "jbox test: false must fail"; exit 1; } || true
check "$(printf 'a\n\nb\n' | "$J" nl | tr -d ' ' | tr '\n' ,)" "1a,,2b," nl
check "$(printf 'a\nb\nc\n' | "$J" tac | tr '\n' ,)" "c,b,a," tac
# rm -r: a folder with everything in it; a symbolic link is removed, not followed; / . .. refused; a folder without -r refused
mkdir -p "$T/rr/a/b" "$T/rr/real/keep"; echo x > "$T/rr/a/b/f"; ln -s "$T/rr/real" "$T/rr/a/lnk"
( cd "$T/rr" && "$J" rm a 2>/dev/null && { echo "jbox test: rm of a folder without -r must fail"; exit 1; } || true )
( cd "$T/rr" && "$J" rm -rf a )
[ ! -e "$T/rr/a" ] && [ -d "$T/rr/real/keep" ] || { echo "jbox test: rm -r (the link must not be followed)"; exit 1; }
"$J" rm -r / >/dev/null 2>&1 && { echo "jbox test: rm -r / must be refused"; exit 1; } || true
( cd "$T/rr" && "$J" rm -r . >/dev/null 2>&1 && { echo "jbox test: rm -r . must be refused"; exit 1; } || true )
"$J" rm -rf "$T/rr/nothing" || { echo "jbox test: rm -rf of nothing must succeed"; exit 1; }
# the app needs no root (owner 2026-12-13): usr/bin is free for cp / mv / rm without JC_ROOT
mkdir -p "$T/app/home" "$T/app/usr/bin"; echo x > "$T/app/usr/bin/tool"
( export PREFIX="$T/app/usr" HOME="$T/app/home"; unset JC_ROOT
  "$J" cp "$T/app/usr/bin/tool" "$T/app/usr/bin/tool2" || { echo "jbox test: cp into usr/bin must work without root"; exit 1; }
  "$J" mv "$T/app/usr/bin/tool2" "$T/app/home/t" || { echo "jbox test: mv out of usr/bin must work without root"; exit 1; }
  "$J" rm "$T/app/usr/bin/tool" || { echo "jbox test: rm in usr/bin must work without root"; exit 1; }
  echo y > "$T/app/home/f"; "$J" rm "$T/app/home/f" || { echo "jbox test: home is free"; exit 1; }
)
# df, ps, hex
"$J" df | head -1 | grep -q "^Filesystem .*1K-blocks .*Used .*Available .*Use% Mounted on$" || { echo "jbox test: df header (POSIX)"; exit 1; }
"$J" df -h / | tail -1 | grep -q " /$" || { echo "jbox test: df of a folder"; exit 1; }
"$J" ps | grep -q "PID" || { echo "jbox test: ps"; exit 1; }
"$J" ps | grep -q "jbox" || { echo "jbox test: ps lists itself"; exit 1; }
printf 'ABC\n' > "$T/x.txt"
check "$("$J" hex "$T/x.txt")" "00000000: 4142 430a                                ABC." hex
# id mktemp readlink shuf comm printenv timeout pgrep pkill
check "$("$J" id -u)" "$(id -u)" "id -u"
check "$("$J" id | grep -c '^uid=[0-9]* gid=[0-9]*$')" "1" "id"
MF=$("$J" mktemp "$T/mk.XXXXXX"); [ -f "$MF" ] && [ "$(stat -c %a "$MF")" = 600 ] || { echo "jbox test: mktemp file"; exit 1; }
MD=$("$J" mktemp -d "$T/md.XXXXXX"); [ -d "$MD" ] || { echo "jbox test: mktemp -d"; exit 1; }
rc=0; "$J" mktemp "$T/bad.XX" >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "jbox test: mktemp needs three X"; exit 1; }
ln -s target.txt "$T/lk"; check "$("$J" readlink "$T/lk")" "target.txt" readlink
rc=0; "$J" readlink "$T/f.txt" >/dev/null 2>&1 || rc=$?; check "$rc" "1" "readlink of a file is 1"
check "$("$J" readlink -f "$T/./f.txt")" "$T/f.txt" "readlink -f"
printf '1\n2\n3\n4\n5\n' > nums
check "$("$J" shuf nums | sort | tr '\n' ' ')" "1 2 3 4 5 " "shuf keeps every line"
check "$("$J" shuf -n 2 nums | wc -l | tr -d ' ')" "2" "shuf -n"
check "$("$J" shuf -i 7-9 | sort | tr '\n' ' ')" "7 8 9 " "shuf -i"
printf 'a\nb\nc\n' > c1; printf 'b\nc\nd\n' > c2
check "$("$J" comm c1 c2 | tr '\t' '>' | tr '\n' ' ')" "a >>b >>c >d " "comm"
check "$("$J" comm -12 c1 c2 | tr '\n' ' ')" "b c " "comm -12"
check "$("$J" comm -3 c1 c2 | tr '\t' '>' | tr '\n' ' ')" "a >d " "comm -3"
check "$(HOME=/h/x "$J" printenv HOME)" "/h/x" printenv
rc=0; env -u NOPE_UNSET "$J" printenv NOPE_UNSET >/dev/null || rc=$?; check "$rc" "1" "printenv of an unset name"
check "$("$J" timeout 5 echo fine)" "fine" "timeout lets a quick command finish"
rc=0; "$J" timeout 1 sleep 6 || rc=$?; check "$rc" "124" "timeout stops a slow command with 124"
rc=0; "$J" timeout 5 sh -c 'exit 7' || rc=$?; check "$rc" "7" "timeout keeps the exit code"
sleep 41 & SL=$!; sleep 0.3
check "$("$J" pgrep -f 'sleep 41' | grep -c "^$SL$")" "1" "pgrep -f"
"$J" pkill -f 'sleep 41'; sleep 0.3; kill -0 $SL 2>/dev/null && { echo "jbox test: pkill did not stop it"; kill $SL; exit 1; }
rc=0; "$J" pgrep -f 'no-such-program-zz9' >/dev/null || rc=$?; check "$rc" "1" "pgrep finds nothing: 1"
echo "jbox test: ok"
check "$(echo 'a b a' | "$J" sed 's/a/X/g')" "X b X" sed-g
check "$(echo 'a b a' | "$J" sed 's/a/X/')" "X b a" sed-first
check "$(printf 'x y\n' | "$J" xargs echo got)" "got x y" xargs
check "$("$J" stat f.txt)" "f.txt: file, 19 bytes" stat
check "$("$J" du f.txt)" "19	f.txt" du
check "$("$J" date +%s | wc -c | tr -d ' ')" "11" date
check "$(seq 1 5 | "$J" less | wc -l | tr -d ' ')" "5" less-pipe
check "$("$J" find . -name 'f.*')" "./f.txt" find
check "$(printf 'a:b\n' | "$J" cut -d : -f 2)" "b" cut
check "$(echo hello | "$J" tr l L)" "heLLo" tr
printf 'one\nTWO\n' > g.txt; printf 'one\ntwo\n' > h.txt
check "$("$J" diff g.txt h.txt)" "< TWO
> two" diff
check "$(printf 'abc\n' | "$J" rev)" "cba" rev
check "$(printf 'abc' | "$J" sha256sum | cut -d ' ' -f 1)" "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad" sha256sum
check "$(printf 'abc' | "$J" md5sum | cut -d ' ' -f 1)" "900150983cd24fb0d6963f7d28e17f72" md5sum
check "$(printf '' | "$J" md5sum | cut -d ' ' -f 1)" "d41d8cd98f00b204e9800998ecf8427e" md5sum-empty
check "$("$J" file f.txt)" "f.txt: ASCII/UTF-8 text" file-text
mkdir -p d.dir; check "$("$J" file d.dir)" "d.dir: directory" file-dir
check "$(printf 'Man' | "$J" base64)" "TWFu" base64
check "$(printf 'TWFu\n' | "$J" base64 -d)" "Man" base64-d
printf 'a\nb\n' > pa.txt; printf '1\n2\n' > pb.txt
check "$("$J" paste pa.txt pb.txt | tr '\t' ,)" "a,1
b,2" paste
check "$(echo abcdefgh | "$J" fold -w 3 | tr '\n' ,)" "abc,def,gh," fold
check "$("$J" printf '%s=%d %x\n' a 5 255)" "a=5 ff" printf
check "$("$J" realpath /a/./b/../c)" "/a/c" realpath
check "$("$J" cmp pa.txt pb.txt | cut -c1-7)" "pa.txt " cmp
# dir: one name on a line into a pipe, sorted without regard to capitals, folders with a /, -a shows the dot names, -l the rights and the size
mkdir -p dirt/Sub dirt/.hid; : > dirt/b.txt; : > dirt/A.txt; printf 'x' > dirt/c.sh; chmod 755 dirt/c.sh
check "$("$J" dir dirt | tr '\n' ,)" "Sub/,A.txt,b.txt,c.sh," dir-sorted
check "$("$J" dir -a dirt | tr '\n' ,)" ".hid/,Sub/,A.txt,b.txt,c.sh," dir-all
check "$("$J" dir -l dirt | grep c.sh | cut -c1-10)" "-rwxr-xr-x" dir-rights
# dir in columns at a terminal (a pseudo terminal of 40 columns): more than one name on a line
cols=$(python3 - "$J" <<'PY'
import pty, os, sys, time, select, struct, fcntl, termios
j = sys.argv[1]
pid, fd = pty.fork()
if pid == 0:
    os.chdir('dirt'); os.environ['TERM'] = 'xterm'
    os.execv(j, ['jbox', 'dir'])
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', 24, 40, 0, 0))
out = b''; end = time.time() + 3
while time.time() < end:
    r, _, _ = select.select([fd], [], [], 0.2)
    if r:
        try: d = os.read(fd, 65536)
        except OSError: break
        if not d: break
        out += d
import re
txt = re.sub(r'\x1b\[[0-9;]*m', '', out.decode(errors='ignore'))
print(len([l for l in txt.replace('\r', '').split('\n') if l.strip()]))
PY
)
check "$cols" "1" dir-columns
# cp copies a file byte for byte (also a zero byte), into a folder, and keeps the right to run
head -c 3000 /dev/urandom > cpb.bin; printf 'a\0b' > cpz.bin
"$J" cp cpb.bin cpb2.bin; "$J" cp cpz.bin dirt; "$J" cp dirt/c.sh cpx.sh
check "$(cmp cpb.bin cpb2.bin && echo same)" "same" cp-bytes
check "$(cmp cpz.bin dirt/cpz.bin && echo same)" "same" cp-zero-byte-into-folder
check "$(test -x cpx.sh && echo exec)" "exec" cp-mode
# man: a manual from the phone (a Markdown file) is shown without the marks of Markdown; the pager finds, jumps, leaves
mkdir -p "$T/home/.jaric/man"
printf '# demo tool\n\nSee [the guide](https://x.org/g) and `code` and **bold**.\n\n## Commands\n\n```\ndemo run\n```\n* one\n- two\n' > "$T/home/.jaric/man/demo.md"
OUT=$(HOME="$T/home" "$J" man demo)
echo "$OUT" | grep -q "^DEMO TOOL$" || { echo "jbox test: man: the heading"; echo "$OUT"; exit 1; }
echo "$OUT" | grep -q "See the guide and code and bold" || { echo "jbox test: man: links and marks"; echo "$OUT"; exit 1; }
echo "$OUT" | grep -q "^    demo run$" || { echo "jbox test: man: code"; exit 1; }
echo "$OUT" | grep -q "^  - one$" || { echo "jbox test: man: lists"; exit 1; }
if HOME="$T/home" "$J" man nosuchtopicxyz > /dev/null 2>&1; then echo "jbox test: man of nothing must fail"; exit 1; fi
# cp -r copies a folder with what is in it (also bytes with zero), mv moves a folder, rm -r removes it; cp without -r refuses a folder
mkdir -p tree/sub/deep && printf 'a\n' > tree/one.txt && printf 'x\0y' > tree/sub/zero.bin && printf 'z' > tree/sub/deep/z.txt
"$J" cp -r tree tree2 || { echo "jbox test: cp -r"; exit 1; }
cmp tree/sub/zero.bin tree2/sub/zero.bin && cmp tree/sub/deep/z.txt tree2/sub/deep/z.txt || { echo "jbox test: cp -r contents"; exit 1; }
if "$J" cp tree treeX > /dev/null 2>&1; then echo "jbox test: cp of a folder without -r must fail"; exit 1; fi
mkdir mvdest && "$J" mv tree2 mvdest || { echo "jbox test: mv of a folder"; exit 1; }
[ -f mvdest/tree2/sub/deep/z.txt ] && [ ! -e tree2 ] || { echo "jbox test: mv of a folder moved nothing"; exit 1; }
# a word where a number is wanted: a message, never a panic
for cmd in "sleep --help" "sleep x" "head -n abc f.num" "tail -n abc f.num" "tree -L zz ."; do
    printf 'x\n' > f.num; rc=0; out=$("$J" $cmd 2>&1) || rc=$?
    case "$out" in *panic*|*exception*) echo "jbox test: $cmd: $out"; exit 1 ;; esac
    [ $rc -ne 0 ] || { echo "jbox test: $cmd must fail"; exit 1; }
done
"$J" sleep 0.1 && "$J" sleep 0s || { echo "jbox test: sleep with a point"; exit 1; }
# uuidgen: random (4) and time-ordered (7) identifiers
python3 - "$J" <<'PY' || { echo "jbox test: uuidgen"; exit 1; }
import subprocess, sys, uuid, re, time
J = sys.argv[1]
def run(*a): return subprocess.run([J, 'uuidgen'] + list(a), capture_output=True, text=True, timeout=20)
form = r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$'
r = run('-n', '2000'); got = r.stdout.split()
assert r.returncode == 0 and len(got) == 2000 and len(set(got)) == 2000 and all(re.match(form, g) and g[14] == '4' for g in got), got[:3]
bits = [bin(uuid.UUID(g).int).count('1') for g in got]; assert 55 < sum(bits) / len(bits) < 72, sum(bits) / len(bits)
t0 = int(time.time() * 1000); r = run('-7', '-n', '9000'); t1 = int(time.time() * 1000); got = r.stdout.split()
assert len(got) == 9000 and all(re.match(form, g) and g[14] == '7' for g in got), got[:3]
assert got == sorted(got) and len(set(got)) == 9000, 'version 7 comes out in order'
for g in (got[0], got[-1]): assert t0 - 5 <= (uuid.UUID(g).int >> 80) <= t1 + 50, (t0, uuid.UUID(g).int >> 80, t1)
assert run('-r').stdout.strip()[14] == '4'
u = run('-u').stdout.strip(); assert u == u.upper() and len(u) == 36
assert run('--help').returncode == 0 and 'uuidgen' in run('--help').stdout
for bad in (['-n', 'x'], ['-n', '0'], ['-n'], ['--wrong']):
    r = run(*bad); assert r.returncode != 0 and 'panic' not in r.stderr and r.stdout == '', (bad, r)
PY
mkdir -p "$T/links"; cp "$J" "$T/links/jbox"; "$J" --install "$T/links" >/dev/null
[ "$("$T/links/uuidgen" | wc -c | tr -d ' ')" = 37 ] || { echo "jbox test: the uuidgen link"; exit 1; }
# dir: by time, by size, the other way round
mkdir sortd; printf 'aaaaaaaaaa' > sortd/b-big; printf 'a' > sortd/c-small; printf 'aaaa' > sortd/a-mid; mkdir sortd/zdir
touch -t 202001010000 sortd/a-mid; touch -t 202101010000 sortd/b-big; touch -t 202201010000 sortd/c-small; touch -t 201901010000 sortd/zdir
check "$("$J" dir -1 sortd | tr '\n' ' ')" "zdir/ a-mid b-big c-small " dir-names
check "$("$J" dir -1 -r sortd | tr '\n' ' ')" "c-small b-big a-mid zdir/ " dir-reverse
check "$("$J" dir -1 -t sortd | tr '\n' ' ')" "c-small b-big a-mid zdir/ " dir-newest
check "$("$J" dir -1tr sortd | tr '\n' ' ')" "zdir/ a-mid b-big c-small " dir-oldest
check "$("$J" dir -1 -S sortd | tr '\n' ' ' | sed 's/zdir\/ //')" "b-big a-mid c-small " dir-largest
E=$(printf '\033')
"$J" tree tree > t.plain; case "$(cat t.plain)" in *"$E"*) echo "jbox test: tree piped must have no colours"; exit 1 ;; esac
"$J" tree -C tree > t.col; grep -q "${E}\[1;34msub/${E}\[0m" t.col && grep -q -- '-- one.txt$' t.col || { echo "jbox test: tree colours: $(cat -v t.col)"; exit 1; }
"$J" rm -rf mvdest tree || { echo "jbox test: rm -rf"; exit 1; }
[ ! -e mvdest ] && [ ! -e tree ] || { echo "jbox test: rm -rf left something"; exit 1; }
if "$J" cp -r mvdest/x mvdest/x/y > /dev/null 2>&1; then echo "jbox test: cp of nothing must fail"; exit 1; fi
# several sources go into a folder (cp a b dir/, mv a b dir/); -n keeps a file that is there; -v says what it does
mkdir sdest && printf '1' > s1.txt && printf '2' > s2.txt
"$J" cp s1.txt s2.txt sdest || { echo "jbox test: cp of two files into a folder"; exit 1; }
[ "$(cat sdest/s1.txt)$(cat sdest/s2.txt)" = "12" ] || { echo "jbox test: cp of two files: contents"; exit 1; }
printf 'new' > s1.txt; "$J" cp -n s1.txt sdest; [ "$(cat sdest/s1.txt)" = "1" ] || { echo "jbox test: cp -n overwrote"; exit 1; }
[ "$("$J" cp -v s2.txt sdest/s3.txt)" = "s2.txt -> sdest/s3.txt" ] || { echo "jbox test: cp -v"; exit 1; }
mkdir sdest2 && "$J" mv s1.txt s2.txt sdest2 || { echo "jbox test: mv of two files"; exit 1; }
[ -f sdest2/s1.txt ] && [ -f sdest2/s2.txt ] && [ ! -e s1.txt ] || { echo "jbox test: mv of two files: result"; exit 1; }
if "$J" mv sdest2/s1.txt sdest2/s2.txt nofolder > /dev/null 2>&1; then echo "jbox test: mv of two files into a non-folder must fail"; exit 1; fi
# jq: paths, [] , select, length, keys, -r, -c
printf '{"name":"ann","tags":["a","b"],"items":[{"n":"x","v":1},{"n":"y","v":5}],"nest":{"k":[1,{"z":"deep"}]}}' > q.json
check "$("$J" jq .name q.json)" '"ann"' jq-name
check "$("$J" jq -r .name q.json)" "ann" jq-raw
check "$("$J" jq -c .tags q.json)" '["a","b"]' jq-compact
check "$("$J" jq '.nest.k[1].z' q.json)" '"deep"' jq-path
check "$("$J" jq -r '.items[] | select(.v > 2) | .n' q.json)" "y" jq-select
check "$("$J" jq '.items | length' q.json)" "2" jq-length
check "$("$J" jq -c keys q.json)" '["name","tags","items","nest"]' jq-keys
check "$("$J" jq .nothing q.json)" "null" jq-null
check "$(cat q.json | "$J" jq -c '.items[0]')" '{"n":"x","v":1}' jq-stdin
# diff -u and patch: a patch made here applies, goes back with -R, and a patch that does not fit changes nothing
seq 1 40 > pa.txt
{ seq 1 4; echo five; seq 6 12; seq 14 20; echo one; echo two; seq 21 34; echo late; seq 36 40; echo tail; } > pb.txt
DRC=0; "$J" diff -u pa.txt pb.txt > p.patch || DRC=$?; [ "$DRC" -eq 1 ] || { echo "jbox test: diff -u must exit 1 when files differ"; exit 1; }
[ "$(head -2 p.patch | tr '\n' ' ')" = "--- pa.txt +++ pb.txt " ] || { echo "jbox test: diff -u headers"; exit 1; }
cp pa.txt pc.txt; "$J" patch pc.txt -i p.patch > /dev/null || { echo "jbox test: patch"; exit 1; }
cmp -s pc.txt pb.txt || { echo "jbox test: patch result"; exit 1; }
"$J" patch -R pc.txt -i p.patch > /dev/null; cmp -s pc.txt pa.txt || { echo "jbox test: patch -R"; exit 1; }
cp pb.txt pd.txt; if "$J" patch pd.txt -i p.patch > /dev/null 2>&1; then echo "jbox test: a patch that does not fit must fail"; exit 1; fi
cmp -s pd.txt pb.txt || { echo "jbox test: a failed patch changed the file"; exit 1; }
printf 'x\ny\n' > same1.txt; cp same1.txt same2.txt; "$J" diff -u same1.txt same2.txt > /dev/null || { echo "jbox test: diff -u of equal files must exit 0"; exit 1; }
# man holds a text for cp mv rm diff patch jq (no network needed); help lists the new commands
for CMD in cp mv rm diff patch jq; do
  "$J" man $CMD 2>/dev/null | grep -qi "$CMD" || { echo "jbox test: man $CMD"; exit 1; }
done
"$J" help | grep -q "jq" && "$J" help | grep -q "patch" || { echo "jbox test: help does not list jq and patch"; exit 1; }
# --install: a stale link (to another program, or to nothing) is made again; a real file stays
mkdir "$T/lnk" && cd "$T/lnk" && ln -s /bin/sh cp && ln -s nowhere sort && printf 'mine' > uniq
"$J" --install . > /dev/null || { echo "jbox test: --install failed"; exit 1; }
[ "$(readlink cp)" = "jbox" ] && [ "$(readlink sort)" = "jbox" ] || { echo "jbox test: --install did not repair a stale link"; exit 1; }
[ "$(cat uniq)" = "mine" ] || { echo "jbox test: --install overwrote a real file"; exit 1; }
cd "$ROOT_DIR"
python3 -I "$ROOT_DIR/pager_test.py" "$J" "$T" || { echo "jbox test: the pager"; exit 1; }
# an unknown long option exits 2 for the applets (CLI-STANDARD section 3); the applets that take text (printf) and `--` are not checked
rc=0; got=$("$J" cat --no-such-option-xyz 2>&1) || rc=$?
[ "$rc" = 2 ] || { echo "jbox test: an unknown option of an applet must exit 2 (got $rc)"; exit 1; }
case "$got" in *'cat: unknown option "--no-such-option-xyz"'*) ;; *) echo "jbox test: the message of an unknown option: $got"; exit 1 ;; esac
rc=0; "$J" nosuchapplet >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || { echo "jbox test: an unknown applet must exit 2 (got $rc)"; exit 1; }
[ "$("$J" printf '--- x\n')" = "--- x" ] || { echo "jbox test: printf of a text that starts with --"; exit 1; }
"$PY" "$ROOT_DIR/test_df.py" "$J" || { echo "jbox test: df (PY=$PY J=$J)"; exit 1; }
