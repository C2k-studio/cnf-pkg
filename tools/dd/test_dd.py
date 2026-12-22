# dd test: the expected files and records lines come from GNU dd run on the same operands (the oracle outside the code under test)
import os, re, subprocess, sys, tempfile
exe = os.path.abspath(sys.argv[1]); T = tempfile.mkdtemp()
src = os.path.join(T, 'src'); open(src, 'wb').write(bytes(i * 7 % 251 for i in range(10000)))
GNU = subprocess.run(['dd', '--version'], capture_output=True).returncode == 0
def go(prog, ops, stdin=None):
    out = os.path.join(T, 'o_' + os.path.basename(prog))
    if os.path.exists(out): os.remove(out)
    ops = [o.replace('OUT', out).replace('SRC', src) for o in ops]
    r = subprocess.run([prog] + ops, input=stdin, capture_output=True)
    data = open(out, 'rb').read() if os.path.exists(out) else r.stdout
    recs = re.findall(rb'^\d+\+\d+ records (?:in|out)$', r.stderr, re.M)
    return r.returncode, data, recs
cases = [['if=SRC', 'of=OUT'], ['if=SRC', 'of=OUT', 'bs=1k'], ['if=SRC', 'of=OUT', 'bs=1000', 'count=3'], ['if=SRC', 'of=OUT', 'ibs=300', 'obs=700'],
         ['if=SRC', 'of=OUT', 'bs=512', 'skip=2', 'count=5'], ['if=SRC', 'of=OUT', 'bs=100', 'seek=3'], ['if=SRC', 'of=OUT', 'bs=4096', 'conv=sync'],
         ['if=SRC', 'of=OUT', 'bs=1', 'count=10', 'skip=5c'], ['if=SRC', 'of=OUT', 'bs=1kB', 'count=2'], ['if=SRC', 'of=OUT', 'bs=7', 'status=none'], ['if=SRC', 'of=OUT', 'count=0']]
for ops in cases:
    g = go('dd', ops); m = go(exe, ops)
    assert g == m, (ops, g[0], m[0], g[2], m[2], g[1][:20] == m[1][:20], len(g[1]), len(m[1]))
# seek into an existing longer file: GNU cuts it after the last byte written, notrunc keeps the tail
for extra in ([], ['conv=notrunc']):
    res = []
    for prog in ('dd', exe):
        out = os.path.join(T, 'ex_' + os.path.basename(prog)); open(out, 'wb').write(b'X' * 3000)
        subprocess.run([prog, 'if=' + src, 'of=' + out, 'bs=100', 'seek=5', 'count=4', *extra], capture_output=True); res.append(open(out, 'rb').read())
    assert res[0] == res[1], (extra, len(res[0]), len(res[1]))
# the standard input and output
g = go('dd', ['bs=64'], stdin=b'hello world\n' * 20); m = go(exe, ['bs=64'], stdin=b'hello world\n' * 20)
assert g == m, (g, m)
# the errors: exit 2 for a wrong word, 1 for a missing file
for bad in (['bs=0'], ['bs=12q'], ['conv=nope'], ['status=loud'], ['--nope'], ['nothing']):
    assert subprocess.run([exe] + bad, capture_output=True).returncode == 2, bad
assert subprocess.run([exe, 'if=' + T + '/missing', 'of=' + T + '/x'], capture_output=True).returncode == 1
r = subprocess.run([exe, 'if=' + src, 'of=' + T + '/big', 'bs=1M', 'count=1'], capture_output=True, text=True)
assert re.search(r'^10000 bytes \(10 kB, 9\.8 KiB\) copied, \d+\.\d{3} s, ', r.stderr, re.M), r.stderr
print('dd test: ok')
