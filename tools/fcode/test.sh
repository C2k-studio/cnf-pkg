#!/bin/sh
# builds fcode and jpty, and drives the editor through a pseudo terminal with keys: typing with auto indent, select + copy + paste, find, save, quit
set -eu
cd "$(dirname "$0")"
HERE=$PWD
sh build.sh >/dev/null
"$PWD/_out/fcode" --help 2>&1 | grep -q "Examples" || { echo "fcode test: --help has examples"; exit 1; }
[ "$(./_out/fcode --version)" = "fcode $(cat VERSION)" ] || { echo "fcode test: --version differs from VERSION"; exit 1; }
./_out/fcode --words | head -1 | grep -q "^# fcode $(cat VERSION)$" || { echo "fcode test: --words: the first line is not # fcode VERSION"; exit 1; }
sh ../jpty/build.sh >/dev/null
PTY="timeout 60 $PWD/../jpty/_out/jpty"
ED="$PWD/_out/fcode"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cd "$T"                          # a short name of the file: the status line is not cut
F=t.jex
( sleep 0.3; printf 'void main() {\r'; sleep 0.3; printf 'jout << "hi";'; sleep 0.3; printf '\023'; sleep 0.4; printf '\021' ) | $PTY -w 80 -h 24 "$ED" "$F" > /dev/null
[ "$(cat "$F")" = 'void main() {
    jout << "hi";
}' ] || { echo "fcode test: typing"; cat -A "$F"; exit 1; }
rm -f "$F"
( sleep 0.3; printf 'hello world'; sleep 0.2; printf '\033[1;2D\033[1;2D\033[1;2D\033[1;2D\033[1;2D'; sleep 0.2; printf '\003'; sleep 0.2; printf '\033[F'; sleep 0.2; printf '\026'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" "$F" > /dev/null
[ "$(cat "$F")" = 'hello worldworld' ] || { echo "fcode test: copy and paste"; cat -A "$F"; exit 1; }
( sleep 0.3; printf '\006'; sleep 0.2; printf 'world\r'; sleep 0.2; printf 'Z'; sleep 0.2; printf '\021'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" "$F" > frames
grep -aq 'unsaved changes' frames || { echo "fcode test: the quit asks when there are changes"; exit 1; }
[ "$(cat "$F")" = 'hello worldworld' ] || { echo "fcode test: a quit without saving must not change the file"; exit 1; }
# brackets and quotes are closed, Enter between { and } opens a block
rm -f "$F"
( sleep 0.3; printf 'void main('; sleep 0.2; printf ')'; sleep 0.2; printf ' {'; sleep 0.2; printf '\r'; sleep 0.2; printf 'jout << "hi";'; sleep 0.3; printf '\023'; sleep 0.4; printf '\021' ) | $PTY -w 80 -h 24 "$ED" "$F" > /dev/null
[ "$(cat "$F")" = 'void main() {
    jout << "hi";
}' ] || { echo "fcode test: closing brackets"; cat -A "$F"; exit 1; }
# a narrow screen (a phone, 40 columns): the keys line and the status line must fit the width, or they wrap and scroll the text off the screen
rm -f "$F"
( sleep 0.3; printf 'hello'; sleep 0.3; printf '\021'; sleep 0.3; printf '\021' ) | $PTY -w 40 -h 30 "$ED" "$F" > narrow
python3 - narrow <<'PY' || { echo "fcode test: a narrow screen"; exit 1; }
import re, sys
b = open(sys.argv[1], 'rb').read().decode('utf8', 'replace')
parts = re.split(r'(\x1b\[\d+;\d+H)', b)
bad = []
for i in range(1, len(parts) - 1, 2):
    text = re.sub(r'\x1b\[[0-9;?]*[A-Za-z]|\x1b\][^\x07]*\x07', '', parts[i + 1]).replace('\r', '').replace('\n', '')
    if len(text) > 40: bad.append((parts[i][2:-1], len(text)))
if bad: print('text longer than the screen at (row;col, length):', sorted(set(bad))[:6]); sys.exit(1)
PY
# the mouse: a click puts the cursor there; a double click and copy and paste
printf 'first line\nhello world\nlast\n' > m.txt
( sleep 0.3; printf '\033[<0;10;2M\033[<0;10;2m'; sleep 0.2; printf 'Z'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" m.txt > /dev/null
[ "$(sed -n 2p m.txt)" = 'hello Zworld' ] || { echo "fcode test: a click"; cat -A m.txt; exit 1; }
( sleep 0.3; printf '\033[<0;5;1M\033[<0;5;1m'; sleep 0.1; printf '\033[<0;5;1M\033[<0;5;1m'; sleep 0.2; printf '\003'; sleep 0.2; printf '\033[<0;3;3M\033[<0;3;3m'; sleep 0.2; printf '\026'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" m.txt > /dev/null
[ "$(sed -n 3p m.txt)" = 'firstlast' ] || { echo "fcode test: a double click, copy and paste"; cat -A m.txt; exit 1; }
# settings: no pairs, a small tab
mkdir -p .config/fcode; printf 'autopair = off\ntabsize = 2\n' > .config/fcode/settings
rm -f s.txt
( sleep 0.3; printf '(\t'; sleep 0.3; printf '\023'; sleep 0.3; printf '\021' ) | HOME="$T" $PTY -w 80 -h 24 "$ED" s.txt > /dev/null
[ "$(cat s.txt)" = '(  ' ] || { echo "fcode test: settings"; cat -A s.txt; exit 1; }
# the extensions: undo and redo, a snippet of J2K, the completion of a word
rm -f u.txt r.txt s.jex w.jex
( sleep 0.3; printf 'abc'; sleep 1.2; printf '\032'; sleep 0.2; printf 'x'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" u.txt > /dev/null
[ "$(cat u.txt)" = 'x' ] || { echo "fcode test: undo"; cat -A u.txt; exit 1; }
( sleep 0.3; printf 'abc'; sleep 1.2; printf '\032'; sleep 0.2; printf '\031'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" r.txt > /dev/null
[ "$(cat r.txt)" = 'abc' ] || { echo "fcode test: redo"; cat -A r.txt; exit 1; }
( sleep 0.3; printf 'main\t'; sleep 0.3; printf 'x'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" s.jex > /dev/null
[ "$(cat s.jex)" = 'void main() {
    x
}' ] || { echo "fcode test: a snippet"; cat -A s.jex; exit 1; }
( sleep 0.3; printf 'String\r'; sleep 0.2; printf 'Str\t'; sleep 0.3; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" w.jex > /dev/null
[ "$(sed -n 2p w.jex)" = 'String' ] || { echo "fcode test: the completion of a word"; cat -A w.jex; exit 1; }
# an extension that you write: a snippet, a word, a command
mkdir -p .config/fcode/extensions/mine
printf 'hi = hello |!\n' > .config/fcode/extensions/mine/snippets
printf 'zebrafish\n' > .config/fcode/extensions/mine/words
printf 'mark = echo marked > %%f.mark\n' > .config/fcode/extensions/mine/commands
rm -f e.txt e.txt.mark
( sleep 0.3; printf 'hi\t'; sleep 0.3; printf 'Z'; sleep 0.2; printf '\r'; sleep 0.2; printf 'zeb\t'; sleep 0.3; printf '\023'; sleep 0.3; printf '\005'; sleep 0.2; printf 'run mark\r'; sleep 0.5; printf '\021' ) | HOME="$T" $PTY -w 80 -h 24 "$ED" e.txt > /dev/null
[ "$(cat e.txt)" = 'hello Z
zebrafish!' ] || { echo "fcode test: extension snippet and word"; cat -A e.txt; exit 1; }
[ "$(cat e.txt.mark 2>/dev/null)" = 'marked' ] || { echo "fcode test: extension command"; exit 1; }
# the errors of the compiler: saving a .jex file with a mistake shows the error and marks the line
rm -f bad.jex
( sleep 0.3; printf 'void main() { int a = ; }'; sleep 0.3; printf '\023'; sleep 1.5; printf '\021'; sleep 0.3; printf '\021' ) | PATH="$(dirname "${JCMP:-$(command -v jcmp)}"):$PATH" $PTY -w 80 -h 24 "$ED" bad.jex > frames
grep -aq 'error 1/' frames || { echo "fcode test: the errors of the compiler"; exit 1; }
# the list of words under the cursor: typing whi shows it, Enter takes the word
rm -f p.jex
( sleep 0.3; printf 'whi'; sleep 0.3; printf '\r'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" p.jex > /dev/null
[ "$(cat p.jex)" = 'while' ] || { echo "fcode test: the list of words"; cat -A p.jex; exit 1; }
# the menu bar and the keys F9 / F11 (scheme devcpp): compile, run, errors; the examples compile
JC="$(command -v "${JCMP:-jexcmp}")"
BT=$(mktemp -d)
PATH="$(dirname "$JC"):$PATH" python3 "$HERE/build_test.py" "$ED" "$BT" > /dev/null || { echo "fcode test: the menu / compile / run"; rm -rf "$BT"; exit 1; }
# every example of the menu compiles and runs
for n in 1 2 3 5; do
    "$ED" --example $n > "$BT/ex$n.jex"
    "${JCMP:-jexcmp}" "$BT/ex$n.jex" -o "$BT/ex$n" > "$BT/ex$n.log" 2>&1 || { echo "fcode test: the example $n does not compile"; cat "$BT/ex$n.log"; rm -rf "$BT"; exit 1; }
    "$BT/ex$n" > /dev/null || { echo "fcode test: the example $n does not run"; rm -rf "$BT"; exit 1; }
done
"$ED" --example 4 > "$BT/ex4.jex"
"${JCMP:-jexcmp}" "$BT/ex4.jex" -o "$BT/ex4" > "$BT/ex4.log" 2>&1 || { echo "fcode test: the example 4 does not compile"; cat "$BT/ex4.log"; rm -rf "$BT"; exit 1; }
rm -rf "$BT"
# the settings of the old name are still read when there are none of the new name
mkdir -p old/.config/coderin; printf 'autopair = off\n' > old/.config/coderin/settings
( cd old && ( sleep 0.3; printf '('; sleep 0.2; printf '\023'; sleep 0.4; printf '\021' ) | HOME="$PWD" $PTY -w 80 -h 24 "$ED" o.txt > /dev/null )
[ "$(cat old/o.txt)" = '(' ] || { echo "fcode test: the settings of coderin"; cat -A old/o.txt; exit 1; }
# several files: Alt+Right goes to the next one; each keeps its text, cursor and undo; a quit asks when a file that is not shown has changes
mkdir -p many && cd many && printf '1\n' > a.txt && printf '2\n' > b.txt
( sleep 0.3; printf '\033[F'; sleep 0.1; printf 'x'; sleep 0.2; printf '\033[1;3C'; sleep 0.2; printf '\033[F'; sleep 0.1; printf 'y'; sleep 0.2; printf '\023'; sleep 0.3
  printf '\033[1;3C'; sleep 0.2; printf 'z'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 40 -h 30 "$ED" a.txt b.txt > /dev/null
[ "$(cat a.txt)" = '1xz' ] && [ "$(cat b.txt)" = '2y' ] || { echo "fcode test: two files: a=$(cat a.txt) b=$(cat b.txt)"; exit 1; }
printf '1\n' > a.txt && printf '2\n' > b.txt
( sleep 0.3; printf 'q'; sleep 0.2; printf '\033[1;3C'; sleep 0.2; printf 'w'; sleep 0.2; printf '\032'; sleep 0.2; printf '\023'; sleep 0.3; printf '\033[1;3D'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 40 -h 30 "$ED" a.txt b.txt > /dev/null
[ "$(cat a.txt)" = 'q1' ] && [ "$(cat b.txt)" = '2' ] || { echo "fcode test: undo belongs to its file: a=$(cat a.txt) b=$(cat b.txt)"; exit 1; }
printf '1\n' > a.txt && printf '2\n' > b.txt
( sleep 0.3; printf 'k'; sleep 0.2; printf '\033[1;3C'; sleep 0.2; printf '\021'; sleep 0.5; printf '\033[1;3C'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 40 -h 30 "$ED" a.txt b.txt > frames
grep -aq 'unsaved' frames || { echo "fcode test: a hidden file with changes: the quit must ask"; exit 1; }
[ "$(cat a.txt)" = 'k1' ] || { echo "fcode test: the quit lost a hidden file: $(cat a.txt)"; exit 1; }
cd ..
echo "fcode test: ok"
# daily use: a paste keeps its own indentation, a large file stays quick, a folder or a binary file is refused, .jex files are checked
D24=$(mktemp -d)
ED="$ED" D="$D24" python3 - <<'PY' || { echo "fcode test: daily use"; exit 1; }
import os, pty, select, time, fcntl, termios, struct, subprocess
D = os.environ['D']; ED = os.environ['ED']
def start(args):
    pid, fd = pty.fork()
    if pid == 0:
        os.chdir(D); os.execve(ED, ['fcode'] + args, dict(os.environ, HOME=D))
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', 24, 60, 0, 0))
    return pid, fd
out = b''
def pump(fd, t=0.5, until=None):
    global out
    end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.05)
        if r:
            try: out += os.read(fd, 65536)
            except OSError: return
        if until and until(): return
def quit(pid, fd):
    for k in (b'\x11', b'\x11', b'\x11'):
        try: os.write(fd, k)
        except OSError: break
        pump(fd, 0.2)
    p, st = os.waitpid(pid, os.WNOHANG)
    if p == 0: os.kill(pid, 9); os.waitpid(pid, 0)
def read(n):
    try: return open(D + '/' + n, 'rb').read()
    except OSError: return None
# a paste
code = 'fn main() {\n    if true {\n        jout << "hi" << nl;\n    }\n}\n'
pid, fd = start(['p.txt']); pump(fd, 1)
assert b'\x1b[?2004h' in out, 'the editor does not ask for bracketed paste'
os.write(fd, b'\x1b[200~' + code.replace('\n', '\r').encode() + b'\x1b[201~'); pump(fd, 0.5); os.write(fd, b'\x13'); pump(fd, 0.7); quit(pid, fd)
assert read('p.txt') == code.encode() + b'\n', 'a paste: %r' % read('p.txt')          # the cursor ends on an empty line of its own
assert b'\x1b[?2004l' in out, 'the paste mode stays on after leaving'
# a large file: open, type, save; select all, delete, save
body = ''.join('line %d of a long file\n' % i for i in range(60000))
open(D + '/big.txt', 'w').write(body)
t0 = time.time(); pid, fd = start(['big.txt']); pump(fd, 1)
os.write(fd, b'Z'); pump(fd, 0.3); os.write(fd, b'\x13'); pump(fd, 6, lambda: read('big.txt') == b'Z' + body.encode())
assert read('big.txt') == b'Z' + body.encode(), 'a large file was not saved in time (%.1f s)' % (time.time() - t0)
os.write(fd, b'\x01'); pump(fd, 0.3); os.write(fd, b'\x7f'); pump(fd, 0.3); os.write(fd, b'\x13'); pump(fd, 6, lambda: read('big.txt') == b'\n')
assert read('big.txt') == b'\n', 'select all and delete in a large file: %d bytes' % len(read('big.txt'))
os.write(fd, b'\x1a'); pump(fd, 0.5); os.write(fd, b'\x13'); pump(fd, 6, lambda: read('big.txt') == b'Z' + body.encode())
assert read('big.txt') == b'Z' + body.encode(), 'undo in a large file'
quit(pid, fd)
# not a text file
os.mkdir(D + '/dir'); open(D + '/bin.dat', 'wb').write(b'\x00\x01\x02ab' * 100)
for name, word in (('dir', 'folder'), ('bin.dat', 'not a text file')):
    r = subprocess.run([ED, name], cwd=D, capture_output=True, text=True, timeout=5)
    assert r.returncode == 1 and word in r.stderr, (name, r.returncode, r.stderr)
assert read('bin.dat') == b'\x00\x01\x02ab' * 100
# a word where a number is wanted never stops the editor
open(D + '/n.txt', 'w').write('a\nb\nc\n'); os.makedirs(D + '/.config/fcode', exist_ok=True); open(D + '/.config/fcode/settings', 'w').write('tabsize = wide\n')
out = b''
pid, fd = start(['n.txt']); pump(fd, 0.6)
for k in (b'\x07', b'x y', b'\r', b'\x05', b'goto abc', b'\r', b'\x07', b'999999999999999999999', b'\r', b'\x07', b'2', b'\r', b'Q', b'\x13'): os.write(fd, k); pump(fd, 0.25)
assert read('n.txt') == b'a\nQb\nc\n', ('go to line', read('n.txt'), out[-300:])
quit(pid, fd); os.remove(D + '/.config/fcode/settings')
# a narrow screen: all of the help is there and nothing is wider than the screen; F10 opens the menu
out = b''
pid, fd = start(['n.txt']); fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', 20, 30, 0, 0)); pump(fd, 0.8); out = b''
os.write(fd, b'\x05'); pump(fd, 0.4); os.write(fd, b'keys help'); pump(fd, 0.4); os.write(fd, b'\r'); pump(fd, 0.8)
for w in (b'Ctrl-S save', b'Ctrl-E palette', b'F8 next error'): assert w in out, ('help', w, out[-900:])
out = b''; os.write(fd, b'\x1b'); pump(fd, 0.3); os.write(fd, b'\x1b[21~'); pump(fd, 0.8)
assert b'Save' in out and b'Search' in out, ('F10', out[-600:])
os.write(fd, b'\x1b'); pump(fd, 0.3); quit(pid, fd)
# no compiler on this machine: compile says how to get it
out = b''
open(D + '/c.jex', 'w').write('int main() { return 0; }\n')
old = os.environ['PATH']; os.environ['PATH'] = '/system/bin'
pid, fd = start(['c.jex']); pump(fd, 0.6); os.write(fd, b'\x1b[20~'); pump(fd, 4, lambda: b'cnf install jex' in out)
assert b'cnf install jex' in out, ('no compiler', out[-500:])
quit(pid, fd); os.environ['PATH'] = old
# in the app (JARIC=1) the dark colours are used: a dark background, light letters
out = b''
os.environ['JARIC'] = '1'
pid, fd = start(['n.txt']); pump(fd, 0.8)
assert b'48;2;13;17;23m' in out and b'48;2;255;255;255m' not in out, ('colours in the app', out[:400])
quit(pid, fd); del os.environ['JARIC']
# a .jex file is compiled when it is saved
out = b''
pid, fd = start(['bad.jex']); pump(fd, 0.6); os.write(fd, b'void main() { int a = ; }'); pump(fd, 0.3); os.write(fd, b'\x13'); pump(fd, 8, lambda: b'error 1/' in out)
assert b'error 1/' in out, 'no compiler errors for a .jex file'
quit(pid, fd)
PY
rm -rf "$D24"
# task 3: commands by id: a bindings file may name a command by its id or by the old short name; the key may be written small
D25=$(mktemp -d); mkdir -p "$D25/.config/fcode"; printf 'ctrl-t = workbench.action.files.save\nCtrl-o = save\nctrl-b = editor.action.deleteLines\n' > "$D25/.config/fcode/bindings"
( sleep 0.3; printf 'one'; sleep 0.3; printf '\024'; sleep 0.4; printf '\021' ) | HOME="$D25" $PTY -w 80 -h 24 "$ED" "$D25/a.txt" > /dev/null
[ "$(cat "$D25/a.txt" 2>/dev/null)" = one ] || { echo "fcode test: a key bound to a command id"; exit 1; }
( sleep 0.3; printf 'two'; sleep 0.3; printf '\017'; sleep 0.4; printf '\021' ) | HOME="$D25" $PTY -w 80 -h 24 "$ED" "$D25/b.txt" > /dev/null
[ "$(cat "$D25/b.txt" 2>/dev/null)" = two ] || { echo "fcode test: a key bound to an old name"; exit 1; }
printf 'x\ny\n' > "$D25/c.txt"
( sleep 0.3; printf '\002'; sleep 0.3; printf '\024'; sleep 0.4; printf '\021' ) | HOME="$D25" $PTY -w 80 -h 24 "$ED" "$D25/c.txt" > /dev/null
[ "$(cat "$D25/c.txt")" = y ] || { echo "fcode test: delete a line by its id"; cat "$D25/c.txt"; exit 1; }
rm -rf "$D25"
# task 4: tabs: Ctrl-PageDown to the next file, Ctrl-W closes (twice when there are changes), a tab line, the quit asks for a hidden one
D26=$(mktemp -d)
( cd "$D26" && ( sleep 0.3; printf 'x'; sleep 0.2; printf '\023'; sleep 0.3; printf '\033[6;5~'; sleep 0.2; printf 'y'; sleep 0.2; printf '\023'; sleep 0.3; printf '\033[5;5~'; sleep 0.2; printf 'z'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 40 -h 30 "$ED" a.txt b.txt > frames )
[ "$(cat "$D26/a.txt")" = xz ] && [ "$(cat "$D26/b.txt")" = y ] || { echo "fcode test: tabs: a=$(cat "$D26/a.txt") b=$(cat "$D26/b.txt")"; exit 1; }
grep -aq 'a.txt' "$D26/frames" && grep -aq 'b.txt' "$D26/frames" || { echo "fcode test: the tab line"; exit 1; }
( cd "$D26" && ( sleep 0.3; printf 'Q'; sleep 0.2; printf '\027'; sleep 0.4; printf '\023'; sleep 0.3; printf '\027'; sleep 0.3; printf 'W'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" a.txt b.txt > frames2 )
grep -aq 'unsaved' "$D26/frames2" && [ "$(cat "$D26/a.txt")" = Qxz ] && [ "$(cat "$D26/b.txt")" = Wy ] || { echo "fcode test: close a tab: a=$(cat "$D26/a.txt") b=$(cat "$D26/b.txt")"; exit 1; }
( cd "$D26" && ( sleep 0.3; printf 'N'; sleep 0.2; printf '\027'; sleep 0.3; printf '\027'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" a.txt b.txt > /dev/null )
[ "$(cat "$D26/a.txt")" = Qxz ] || { echo "fcode test: a tab closed twice keeps the file"; exit 1; }
( cd "$D26" && ( sleep 0.3; printf 'U'; sleep 0.2; printf '\033[6;5~'; sleep 0.2; printf '\021'; sleep 0.4; printf '\021' ) | $PTY -w 80 -h 24 "$ED" a.txt b.txt > frames3 )
grep -aq 'unsaved changes' "$D26/frames3" || { echo "fcode test: quit asks for a hidden changed tab"; exit 1; }
rm -rf "$D26"
# task 5: quick open (Ctrl-P) and the command palette (Ctrl-E, F1)
D27=$(mktemp -d); mkdir -p "$D27/sub" "$D27/.git" "$D27/_out"; printf 'in b\n' > "$D27/sub/b.txt"; echo x > "$D27/.git/hidden.txt"; echo x > "$D27/_out/built.txt"; printf 'a\n' > "$D27/a.txt"
( cd "$D27" && ( sleep 0.3; printf '\020'; sleep 0.5; printf 'b.t'; sleep 0.3; printf '\r'; sleep 0.3; printf 'Q'; sleep 0.2; printf '\005'; sleep 0.4; printf 'save'; sleep 0.3; printf '\r'; sleep 0.4; printf '\021' ) | $PTY -w 40 -h 24 "$ED" a.txt > frames )
[ "$(cat "$D27/sub/b.txt")" = "Qin b" ] || { echo "fcode test: quick open and the palette: $(cat "$D27/sub/b.txt")"; exit 1; }
grep -aq 'built.txt\|hidden.txt' "$D27/frames" && { echo "fcode test: quick open lists hidden or built files"; exit 1; }
( cd "$D27" && ( sleep 0.3; printf '\033OP'; sleep 0.4; printf 'zzzz'; sleep 0.3; printf '\033'; sleep 0.4; printf 'K'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 40 -h 24 "$ED" a.txt > /dev/null )
[ "$(cat "$D27/a.txt")" = Ka ] || { echo "fcode test: Esc leaves the palette: $(cat "$D27/a.txt")"; exit 1; }
n=$(python3 -c "print('n'*80)"); printf 'long\n' > "$D27/$n.txt"
( cd "$D27" && ( sleep 0.3; printf '\020'; sleep 0.4; printf 'nnnn'; sleep 0.3; printf '\r'; sleep 0.3; printf 'L'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 40 -h 24 "$ED" a.txt > /dev/null )
[ "$(cat "$D27/$n.txt")" = Llong ] || { echo "fcode test: quick open of a long name"; exit 1; }
rm -rf "$D27"
# task 6: replace at each place, comment a line, move and copy lines
D28=$(mktemp -d); printf 'aa aaaa\n' > "$D28/r.txt"
( cd "$D28" && ( sleep 0.3; printf '\010'; sleep 0.3; printf 'aa\r'; sleep 0.3; printf 'b\r'; sleep 0.3; printf 'a'; sleep 0.3; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" r.txt > /dev/null )
[ "$(cat "$D28/r.txt")" = "b bb" ] || { echo "fcode test: replace all: $(cat "$D28/r.txt")"; exit 1; }
printf 'x x x\n' > "$D28/q.txt"
( cd "$D28" && ( sleep 0.3; printf '\010'; sleep 0.3; printf 'x\r'; sleep 0.3; printf 'Y\r'; sleep 0.3; printf 'y'; sleep 0.2; printf 'n'; sleep 0.2; printf 'q'; sleep 0.3; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" q.txt > /dev/null )
[ "$(cat "$D28/q.txt")" = "Y x x" ] || { echo "fcode test: replace one by one: $(cat "$D28/q.txt")"; exit 1; }
printf '    int a;\nint b;\n' > "$D28/c.jex"
( cd "$D28" && ( sleep 0.3; printf '\037'; sleep 0.3; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" c.jex > /dev/null )
[ "$(head -1 "$D28/c.jex")" = "    // int a;" ] || { echo "fcode test: comment: $(head -1 "$D28/c.jex")"; exit 1; }
( cd "$D28" && ( sleep 0.3; printf '\037'; sleep 0.3; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" c.jex > /dev/null )
[ "$(head -1 "$D28/c.jex")" = "    int a;" ] || { echo "fcode test: uncomment: $(head -1 "$D28/c.jex")"; exit 1; }
printf 'one\ntwo\n' > "$D28/m.sh"
( cd "$D28" && ( sleep 0.3; printf '\033[1;3B'; sleep 0.3; printf '\014'; sleep 0.3; printf '\037'; sleep 0.3; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" m.sh > /dev/null )
[ "$(cat "$D28/m.sh")" = "$(printf 'two\none\n# one')" ] || { echo "fcode test: move, copy, comment: $(cat "$D28/m.sh")"; exit 1; }
rm -rf "$D28"
# task 7: many cursors: Ctrl-D takes the word and then the next same one; typing changes all of them; one undo gives all back
D29=$(mktemp -d); printf 'ab ab ab\n' > "$D29/a.txt"
( cd "$D29" && ( sleep 0.3; printf '\004'; sleep 0.2; printf '\004'; sleep 0.2; printf '\004'; sleep 0.2; printf 'X'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" a.txt > /dev/null )
[ "$(cat "$D29/a.txt")" = "X X X" ] || { echo "fcode test: three cursors: $(cat "$D29/a.txt")"; exit 1; }
printf 'ab\nab\n' > "$D29/b.txt"
( cd "$D29" && ( sleep 0.3; printf '\004'; sleep 0.2; printf '\004'; sleep 0.2; printf 'Y'; sleep 0.1; printf 'Z'; sleep 0.1; printf '\177'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" b.txt > /dev/null )
[ "$(cat "$D29/b.txt")" = "$(printf 'Y\nY')" ] || { echo "fcode test: two lines, typing and backspace: $(cat "$D29/b.txt")"; exit 1; }
printf 'ab ab\n' > "$D29/c.txt"
( cd "$D29" && ( sleep 0.3; printf '\004'; sleep 0.2; printf '\004'; sleep 0.2; printf 'Q'; sleep 1.2; printf '\032'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" c.txt > /dev/null )
[ "$(cat "$D29/c.txt")" = "ab ab" ] || { echo "fcode test: one undo for all: $(cat "$D29/c.txt")"; exit 1; }
( cd "$D29" && ( sleep 0.3; printf '\004'; sleep 0.2; printf '\004'; sleep 0.2; printf '\033'; sleep 0.4; printf '!'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 80 -h 24 "$ED" c.txt > /dev/null )
case "$(cat "$D29/c.txt")" in *'!'*) ;; *) echo "fcode test: Esc leaves the extra cursors, not the editor: $(cat "$D29/c.txt")"; exit 1 ;; esac
[ "$(tr -cd '!' < "$D29/c.txt" | wc -c)" = 1 ] || { echo "fcode test: after Esc only one cursor: $(cat "$D29/c.txt")"; exit 1; }
rm -rf "$D29"
# task 8: the file tree (Ctrl-B): below 80 columns it covers the text; from 80 it takes 24 columns at the left
D30=$(mktemp -d); mkdir -p "$D30/sub"; printf 'a\n' > "$D30/a.txt"; printf 'b\n' > "$D30/sub/b.txt"
( cd "$D30" && ( sleep 0.3; printf '\002'; sleep 0.3; printf '\033[B'; sleep 0.2; printf '\r'; sleep 0.3; printf '\033[B'; sleep 0.2; printf '\r'; sleep 0.3; printf 'Z'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 40 -h 24 "$ED" a.txt > /dev/null )
case "$(cat "$D30/a.txt")$(cat "$D30/sub/b.txt" 2>/dev/null)" in *Z*) ;; *) echo "fcode test: the tree opens an entry: a=$(cat "$D30/a.txt") sub/b=$(cat "$D30/sub/b.txt" 2>/dev/null)"; exit 1 ;; esac
( cd "$D30" && ( sleep 0.3; printf '\002'; sleep 0.3; printf 'Q'; sleep 0.2; printf '\023'; sleep 0.3; printf '\021' ) | $PTY -w 100 -h 24 "$ED" a.txt > frames )
grep -aq '\[1;25H' "$D30/frames" || { echo "fcode test: at 100 columns the text starts after column 24"; exit 1; }
[ "$(cat "$D30/a.txt")" = Qa ] || { echo "fcode test: the tree at a wide screen does not block typing: $(cat "$D30/a.txt")"; exit 1; }
rm -rf "$D30"
# task 9: a recovery copy: 2 seconds of change writes one, a crash keeps it, a save (or a clean quit) removes it
D31=$(mktemp -d)
ED="$ED" D="$D31" python3 - <<'PY' || { echo "fcode test: a recovery copy"; exit 1; }
import os, pty, select, time, fcntl, termios, struct
D = os.environ['D']; ED = os.environ['ED']
def start(args):
    pid, fd = pty.fork()
    if pid == 0:
        os.chdir(D); os.execve(ED, ['fcode'] + args, dict(os.environ, HOME=D))
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', 24, 60, 0, 0))
    return pid, fd
out = b''
def pump(fd, t=0.5, until=None):
    global out
    end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.05)
        if r:
            try: out += os.read(fd, 65536)
            except OSError: return
        if until and until(): return
def quit(pid, fd):
    for k in (b'\x11', b'\x11', b'\x11'):
        try: os.write(fd, k)
        except OSError: break
        pump(fd, 0.2)
    p, st = os.waitpid(pid, os.WNOHANG)
    if p == 0: os.kill(pid, 9); os.waitpid(pid, 0)
rec = D + '/.cache/fcode/rec.txt'
pid, fd = start(['rec.txt']); pump(fd, 0.6)
os.write(fd, b'hello recovery'); pump(fd, 3, lambda: os.path.exists(rec))
assert os.path.exists(rec), 'no recovery copy was written after 2 seconds of change'
assert open(rec).read() == 'hello recovery\n', 'the recovery copy: %r' % open(rec).read()
os.kill(pid, 9); os.waitpid(pid, 0)                          # a real crash, not Ctrl-Q
out = b''
pid, fd = start(['rec.txt']); pump(fd, 0.6)
assert b'recovery copy' in out, ('no recovery prompt after a crash', out[-400:])
os.write(fd, b'y\r'); pump(fd, 0.4)
os.write(fd, b'\x13'); pump(fd, 0.5)                         # Ctrl-S saves the recovered text
quit(pid, fd)
assert open(D + '/rec.txt').read() == 'hello recovery\n', 'the recovered text was not saved'
assert not os.path.exists(rec), 'the recovery copy stayed after a save'
# a fresh file, saved right away: no recovery copy is ever left behind
pid, fd = start(['clean.txt']); pump(fd, 0.4)
os.write(fd, b'ok'); pump(fd, 0.2); os.write(fd, b'\x13'); pump(fd, 0.4)
quit(pid, fd)
assert not os.path.exists(D + '/.cache/fcode/clean.txt'), 'a fresh save left a recovery copy'
PY
rm -rf "$D31"

# 0.9.4: the prompt of a long line does not scroll a narrow screen; a bracket and its mate, and every place of a searched word, have a soft colour
D32=$(mktemp -d); mkdir -p "$D32/.config/fcode"; printf 'colorscheme = devcpp\n' > "$D32/.config/fcode/settings"; printf 'a\n' > "$D32/a.txt"
( cd "$D32" && ( sleep 0.5; printf '\033[21~'; sleep 0.3; printf '\033[B'; sleep 0.3; printf '\r'; sleep 0.4; for i in 1 2 3 4 5 6; do printf 'x'; sleep 0.15; done; sleep 0.3; printf '\033'; sleep 0.3; printf '\021'; sleep 0.3; printf '\021' ) | HOME="$D32" $PTY -w 30 -h 20 "$ED" a.txt > frames32 )
python3 -I - "$D32/frames32" <<'PY'
import re, sys
d = open(sys.argv[1], 'rb').read()
segs = [m.group(1).decode('utf-8', 'replace') for m in re.finditer(rb'\x1b\[\d+;1H\x1b\[7m(.*?)\x1b\[0m', d)]
ex = [s for s in segs if s.rstrip().endswith('> xxxxxx') or 'example:' in s]
assert ex, ('the examples prompt was not drawn', segs[-5:])
assert all(len(s.rstrip()) <= 29 for s in segs), ('a prompt is wider than the 30 columns: it would scroll the screen at every key', [len(s.rstrip()) for s in segs])
PY
[ $? = 0 ] || { echo "fcode test: a prompt wider than the screen"; exit 1; }
rm -rf "$D32"
D33=$(mktemp -d); printf '(a)\n' > "$D33/b.txt"; printf 'ab\n' > "$D33/c.txt"
MATCH='48;2;40;48;80m'
( cd "$D33" && ( sleep 0.6; printf '\021'; sleep 0.3; printf '\021' ) | $PTY -w 40 -h 10 "$ED" b.txt > fb )
( cd "$D33" && ( sleep 0.6; printf '\021'; sleep 0.3; printf '\021' ) | $PTY -w 40 -h 10 "$ED" c.txt > fc )
[ "$(grep -ao "$MATCH" "$D33/fb" | wc -l)" -ge 2 ] || { echo "fcode test: the cursor on ( must colour ( and ) softly"; exit 1; }
[ "$(grep -ao "$MATCH" "$D33/fc" | wc -l)" = 0 ] || { echo "fcode test: no bracket, no soft colour"; exit 1; }
printf 'foo bar foo\nxfoo\nFoo\n' > "$D33/f.txt"
( cd "$D33" && ( sleep 0.5; printf '\006'; sleep 0.3; printf 'foo\r'; sleep 0.4; printf '\021'; sleep 0.3; printf '\021' ) | $PTY -w 60 -h 10 "$ED" f.txt > ff )
[ "$(grep -ao "$MATCH" "$D33/ff" | wc -l)" -ge 3 ] || { echo "fcode test: every place of the searched word is coloured"; exit 1; }
grep -aq '(4 in the text' "$D33/ff" || { echo "fcode test: the search says how many places there are (smart case: foo finds Foo too): $(grep -ao 'found: [^|]*' "$D33/ff" | head -2)"; exit 1; }
( cd "$D33" && ( sleep 0.5; printf '\006'; sleep 0.3; printf 'Foo\r'; sleep 0.4; printf '\033'; sleep 0.4; printf '\021'; sleep 0.3; printf '\021' ) | $PTY -w 60 -h 10 "$ED" f.txt > fg )
grep -aq '(1 in the text' "$D33/fg" || { echo "fcode test: a word with a capital letter is searched as it is"; exit 1; }
grep -aq 'are hidden' "$D33/fg" || { echo "fcode test: Esc hides the places first (does not leave)"; exit 1; }
rm -rf "$D33"
echo "fcode test: 0.9.4 ok"

# 0.9.5: symbols as in VS Code: the function the cursor is in is in the status line; F6 symbols, F7 every place of the word, F12 the definition
D34=$(mktemp -d); printf 'struct P {\n  i64 x;\n}\n\nfnv helper() {\n    jout << "a";\n}\n\nfnv main() {\nhelper();\nhelper();\n}\n' > "$D34/t.jex"
( cd "$D34" && ( sleep 0.5; printf '\007'; sleep 0.3; printf '10\r'; sleep 0.4; printf '\033[18~'; sleep 0.4; printf '\033'; sleep 0.3; printf '\033[24~'; sleep 0.4; printf '\033[17~'; sleep 0.4; printf '\033'; sleep 0.3; printf '\021'; sleep 0.3; printf '\021' ) | $PTY -w 70 -h 12 "$ED" t.jex > fs )
grep -aq '\[main\]' "$D34/fs" || { echo "fcode test: the status line names the function the cursor is in"; exit 1; }
grep -aq 'helper x3' "$D34/fs" || { echo "fcode test: F7 lists every place of the word under the cursor (3 lines)"; exit 1; }
grep -aq 'helper defined' "$D34/fs" || { echo "fcode test: F12 goes to the definition"; exit 1; }
grep -aq 'symbol:' "$D34/fs" && grep -aq 'line 9' "$D34/fs" || { echo "fcode test: F6 lists the symbols with their lines"; exit 1; }
rm -rf "$D34"
python3 "$HERE/cursor_test.py" "$HERE/_out/fcode" >/dev/null || { echo "fcode test: the cursor (cursor_test.py): wide letters, Thai marks, tabs"; exit 1; }
python3 "$HERE/scroll_test.py" "$HERE/_out/fcode" >/dev/null || { echo "fcode test: the view (scroll_test.py): the edge, PageDown, the swipe, the column of Up / Down"; exit 1; }
# docs/CLI-STANDARD.md: a wrong flag is marked with the word that was meant (exit 2)
rc=0; got=$("$HERE/_out/fcode" --hlep </dev/null 2>&1) || rc=$?
[ "$rc" = 2 ] || { echo "fcode test: a wrong flag must exit 2 (got $rc)"; exit 1; }
case "$got" in *'unknown flag "--hlep"'*'^^^^^^'*'did you mean:  fcode --help'*) ;; *) echo "fcode test: the message of a wrong flag: $got"; exit 1 ;; esac
python3 "$HERE/pair_click_test.py" "$ED" || exit 1
echo "fcode test: ok"
