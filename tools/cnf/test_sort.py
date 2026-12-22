# test_sort.py CNF: every list that cnf prints is A to Z, case ignored (owner 2026-12-23). Each list is fed in a mixed order (capitals, a name that is a prefix of another)
# from a local fixture; the expected order is worked out here by hand: alpha, Alpha2, apple, Beta, mid, Zeta.
import json, os, shutil, subprocess, sys, tempfile
cnf = os.path.abspath(sys.argv[1]); T = tempfile.mkdtemp()
MIXED = ['Zeta', 'apple', 'mid', 'Beta', 'alpha', 'Alpha2']
WANT = ['alpha', 'Alpha2', 'apple', 'Beta', 'mid', 'Zeta']
bad = 0
def expect(name, got, want=WANT):
    global bad
    if got != want: bad += 1; print('FAIL', name, '\n   got :', got, '\n   want:', want)
def run(args, env=None, cwd=T):
    e = dict(os.environ, HOME=T, TERM='dumb', NO_COLOR='1'); e['PREFIX'] = os.path.join(T, 'usr'); os.makedirs(os.path.join(T, 'usr', 'bin'), exist_ok=True); e.update(env or {})
    r = subprocess.run([cnf] + args, cwd=cwd, env=e, capture_output=True, text=True, timeout=60)
    return r.stdout + r.stderr
def first_words(out, skip=lambda l: False):
    return [l.split()[0] for l in out.splitlines() if l.strip() and not skip(l)]
raw = os.path.join(T, 'raw'); os.makedirs(raw)
open(os.path.join(raw, 'tools.txt'), 'w').write(''.join('%s|the tool %s|basics\n' % (n, n) for n in MIXED))
open(os.path.join(raw, 'versions.txt'), 'w').write(''.join('%s 1.0.0\n' % n for n in MIXED))
env = {'JCMPTOOLS_RAW': 'file://' + raw}
# cnf tools GROUP and cnf search WORD (both read tools.txt)
out = run(['tools', 'basics'], env)
expect('cnf tools basics', [l.split()[0] for l in out.splitlines() if l.startswith('  ') and l.split()[0] in MIXED])
out = run(['search', 'tool'], env)
expect('cnf search tool', [l.split()[0] for l in out.splitlines() if l.startswith('  ') and l.split()[0] in MIXED])
# cnf pkg search / list: the index is JSON
idx = os.path.join(T, 'index.json')
json.dump([{'name': n, 'version': '1.0', 'size': 10, 'unpacked': 20} for n in MIXED], open(idx, 'w'))
out = run(['pkg', 'search'], {'JC_PKG_INDEX': idx})
expect('cnf pkg search', first_words(out)[:6])
# the libraries: index lines "NAME VERSION URL SHA"
lidx = os.path.join(T, 'libindex.txt')
open(lidx, 'w').write(''.join('%s 1.0 file:///x %s\n' % (n, '0' * 64) for n in MIXED))
lib = os.path.join(T, 'Library'); os.makedirs(lib)
out = run(['lib', 'list'], {'JGET_INDEX': 'file://' + lidx, 'JGET_LIB': lib})
expect('cnf lib list', [l.split()[0] if l.split()[0] != '*' else l.split()[1] for l in out.splitlines() if l.strip()][:6])
for n in MIXED: open(os.path.join(lib, n + '.j'), 'w').write('')
out = run(['lib', 'installed'], {'JGET_LIB': lib})
expect('cnf lib installed', out.split()[:6])
# cnf list: tools updated by cnf are known by their .NAME.version file next to the program
b = os.path.join(T, 'binx'); os.makedirs(b); shutil.copy(cnf, os.path.join(b, 'cnf'))
for n in MIXED: open(os.path.join(b, '.%s.version' % n), 'w').write('1.0.0\n')
r = subprocess.run([os.path.join(b, 'cnf'), 'list'], cwd=T, env=dict(os.environ, HOME=T, TERM='dumb', NO_COLOR='1'), capture_output=True, text=True, timeout=60)
got = [l.split()[0] for l in r.stdout.splitlines() if l.startswith('  ') and l.split()[0] in MIXED]
expect('cnf list (tools updated by cnf)', got)
# cnf --words: the commands, A to Z
cmds = [l.split()[1] for l in run(['--words']).splitlines() if l.startswith('cmd ')]
expect('cnf --words (cmd lines)', cmds, sorted(cmds, key=str.lower))
w = run(['words']).split()
expect('cnf words', w, sorted(w, key=str.lower))
if bad: print('cnf sort test: %d lists are not A to Z' % bad); sys.exit(1)
print('cnf sort test: ok (9 lists A to Z)')
