# install test: every case runs GNU install and ours on a fresh folder; the files, their modes and the exit codes must be equal
import os, shutil, stat, subprocess, sys, tempfile
exe = os.path.abspath(sys.argv[1]); T = tempfile.mkdtemp()
def rd(p):
    try: return open(p, 'rb').read()
    except PermissionError: return b'?'
def tree(root):
    out = {}
    for r, d, f in os.walk(root):
        for n in d + f:
            p = os.path.join(r, n); s = os.lstat(p)
            out[os.path.relpath(p, root)] = (stat.S_IMODE(s.st_mode), None if os.path.isdir(p) else rd(p))
    return out
def fresh(name):
    w = os.path.join(T, name)
    if os.path.exists(w): shutil.rmtree(w)
    os.makedirs(os.path.join(w, 'dir')); open(os.path.join(w, 'a'), 'wb').write(b'AAA\0\xff'); open(os.path.join(w, 'b'), 'w').write('bbb'); os.chmod(os.path.join(w, 'a'), 0o600)
    open(os.path.join(w, 'old'), 'w').write('old contents that are longer')
    return w
cases = [['a', 'x'], ['-m', '644', 'a', 'x'], ['a', 'b', 'dir'], ['-t', 'dir', 'a', 'b'], ['-d', 'p/q/r'], ['-d', '-m', '700', 'p'], ['-D', 'a', 'n/m/x'],
         ['a', 'dir'], ['a', 'old'], ['-m', '4755', 'a', 'x'], ['nothing', 'x'], ['a', 'b', 'old'], ['-m', '9', 'a', 'x'], ['-v', 'a', 'x'], ['-m', '0', 'a', 'x'], ['-d'], ['a']]
for ops in cases:
    res = []
    for prog in ('install', exe):
        w = fresh(os.path.basename(prog)); r = subprocess.run([prog] + ops, cwd=w, capture_output=True, text=True)
        res.append((r.returncode, tree(w), r.stdout.replace(prog, 'P')))
    g, m = res
    assert g[0] == m[0], (ops, g[0], m[0])
    assert g[1] == m[1], (ops, sorted(g[1]), sorted(m[1]))
    assert g[2] == m[2], (ops, g[2], m[2])
for bad in (['--nope'], ['-m']):
    assert subprocess.run([exe] + bad, capture_output=True).returncode == 2, bad
print('install test: ok')
