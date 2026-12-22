# ar test: an archive written by ours is read by GNU ar, one written by GNU ar is read by ours; names, contents and modes are compared (the oracle is GNU ar)
import os, subprocess, sys, tempfile
exe = os.path.abspath(sys.argv[1]); T = tempfile.mkdtemp(); W = os.path.join(T, 'w'); os.makedirs(W)
files = {'short.txt': b'abc', 'even.bin': bytes(range(200)), 'a_name_longer_than_sixteen.dat': b'long name\n' * 7, 'empty': b'', 'odd7': b'1234567', 'zz_another_very_long_member_name.o': bytes(255 for _ in range(33))}
for n, d in files.items(): open(os.path.join(W, n), 'wb').write(d)
def run(prog, *a, cwd=W):
    return subprocess.run([prog, *a], cwd=cwd, capture_output=True)
def names(prog, arc): return run(prog, 't', arc).stdout.decode().split()
def unpack(prog, arc):
    d = tempfile.mkdtemp(); r = run(prog, 'x', arc, cwd=d); assert r.returncode == 0, r
    return {n: open(os.path.join(d, n), 'rb').read() for n in os.listdir(d)}
order = list(files)
mine = os.path.join(T, 'mine.a'); gnu = os.path.join(T, 'gnu.a')
r = run(exe, 'rc', mine, *order); assert r.returncode == 0 and r.stderr == b'', r
assert run('ar', 'rcD', gnu, *order).returncode == 0
for arc in (mine, gnu):
    for prog in ('ar', exe):
        assert names(prog, arc) == order, (arc, prog, names(prog, arc))
        assert unpack(prog, arc) == files, (arc, prog)
assert run(exe, 'p', mine, 'odd7').stdout == b'1234567'
# our file and the GNU file must have the same bytes when the times are zero
assert open(mine, 'rb').read() == open(gnu, 'rb').read(), 'archive bytes differ from ar rcD'
# replace, append and delete: GNU reads the result
a = os.path.join(T, 'ops.a')
run(exe, 'rc', a, 'short.txt', 'even.bin'); open(os.path.join(W, 'short.txt'), 'wb').write(b'NEW')
run(exe, 'r', a, 'short.txt'); run(exe, 'q', a, 'empty', 'odd7'); run(exe, 'd', a, 'even.bin')
assert names('ar', a) == ['short.txt', 'empty', 'odd7'], names('ar', a)
assert run('ar', 'p', a, 'short.txt').stdout == b'NEW'
# errors
for bad in (['z', a], ['t'], ['r', os.path.join(T, 'x.a')]):
    assert run(exe, *bad).returncode == 2, bad
assert run(exe, 't', os.path.join(T, 'missing.a')).returncode == 1
open(os.path.join(T, 'text.a'), 'w').write('not an archive')
assert run(exe, 't', os.path.join(T, 'text.a')).returncode == 1
assert run(exe, 'x', mine, 'nope').returncode == 1
print('ar test: ok')
