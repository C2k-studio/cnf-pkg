# test_du.py DU: du against the numbers that Python reads from the file system (os.stat: st_blocks, st_size, st_nlink): what POSIX / GNU du count.
# A tree with a hard link (two names, counted once), a sparse-looking file, an empty folder; the expected numbers come from os.stat, not from du.
import os, subprocess, sys, tempfile, math, shutil
du = os.path.abspath(sys.argv[1])
T = tempfile.mkdtemp()
root = os.path.join(T, 'tree')
for d in ('a/b', 'c', 'empty'): os.makedirs(os.path.join(root, d))
def put(rel, n):
    open(os.path.join(root, rel), 'wb').write(b'x' * n)
put('a/f1', 5000); put('a/b/f2', 100000); put('c/big', 1048576); put('top', 1)
linked = subprocess.run(['ln', os.path.join(root, 'a/b/f2'), os.path.join(root, 'c/second-name')], capture_output=True).returncode == 0       # Android does not allow a hard link to an app: then that part is skipped
if not linked: print('du test: SKIP the hard link (the system refuses ln here)')
def run(*args):
    r = subprocess.run([du] + list(args), capture_output=True, text=True, cwd=T)
    return r.returncode, r.stdout, r.stderr
def blocks_of(path, seen):
    st = os.stat(path, follow_symlinks=False)
    total = st.st_blocks * 512
    if os.path.isdir(path) and not os.path.islink(path):
        for n in sorted(os.listdir(path)): total += blocks_of(os.path.join(path, n), seen)
        return total
    if st.st_nlink > 1:
        if (st.st_dev, st.st_ino) in seen: return 0
        seen.add((st.st_dev, st.st_ino))
    return total
def apparent_of(path, seen):
    st = os.stat(path, follow_symlinks=False)
    total = st.st_size
    if os.path.isdir(path) and not os.path.islink(path):
        for n in sorted(os.listdir(path)): total += apparent_of(os.path.join(path, n), seen)
        return total
    if st.st_nlink > 1:
        if (st.st_dev, st.st_ino) in seen: return 0
        seen.add((st.st_dev, st.st_ino))
    return total
def lines_of(out): return [l.split('\t') for l in out.strip().split('\n') if l]
def fail(m): print('du test:', m); shutil.rmtree(T, True); sys.exit(1)
# 1. the room on the disk, in 1K blocks rounded up, folders after what is in them (names sorted)
rc, out, err = run('tree')
if rc != 0: fail('rc %d %s' % (rc, err))
got = {p: int(n) for n, p in lines_of(out)}
for d in ('tree/a/b', 'tree/a', 'tree/c', 'tree/empty'):
    want = math.ceil(blocks_of(os.path.join(T, d), set()) / 1024)
    # a hard link is counted in the first folder that reaches it: only the total and the folder that owns the first name are checked
    if d in ('tree/c',): continue
    if got.get(d) != want: fail('%s: got %s want %s' % (d, got.get(d), want))
want_total = math.ceil(blocks_of(root, set()) / 1024)
if got['tree'] != want_total: fail('total: got %s want %s' % (got['tree'], want_total))
if [p for _, p in lines_of(out)][-1] != 'tree': fail('the argument must come last: %s' % out)
# 2. -s, -c
rc, out, _ = run('-s', 'tree')
if lines_of(out) != [[str(want_total), 'tree']]: fail('-s: %r' % out)
rc, out, _ = run('-sc', 'tree', 'tree/a')
ls = lines_of(out)
if [p for _, p in ls] != ['tree', 'tree/a', 'total']: fail('-c: %r' % out)
# 3. -a lists the files; -b is the length: a file is exact, a folder is its own length plus what is in it
rc, out, _ = run('-ab', 'tree')
g = {p: int(n) for n, p in lines_of(out)}
if g['tree/a/f1'] != 5000 or g['tree/c/big'] != 1048576 or g['tree/top'] != 1: fail('-ab files: %r' % g)
if linked and 'tree/c/second-name' in g and 'tree/a/b/f2' in g: fail('a file with two names is counted once: %r' % g)
if g['tree'] != apparent_of(root, set()): fail('-b total: got %s want %s' % (g['tree'], apparent_of(root, set())))
rc, out, _ = run('--apparent-size', '-s', 'tree')
if lines_of(out)[0][0] != str(math.ceil(apparent_of(root, set()) / 1024)): fail('--apparent-size is the length in 1K units: %r' % out)
# 4. the depth
rc, out, _ = run('-d', '1', 'tree'); names = [p for _, p in lines_of(out)]
if names != ['tree/a', 'tree/c', 'tree/empty', 'tree']: fail('-d 1: %r' % names)
rc, out, _ = run('--max-depth=0', 'tree'); names = [p for _, p in lines_of(out)]
if names != ['tree']: fail('--max-depth=0: %r' % names)
# 5. the units
rc, out, _ = run('-h', '-s', 'tree/c')
if not out.split('\t')[0].endswith('M'): fail('-h: %r' % out)
rc, out, _ = run('-m', '-s', 'tree/c')
if int(out.split('\t')[0]) != math.ceil(blocks_of(os.path.join(root, 'c'), set()) / 1048576): fail('-m: %r' % out)
# 6. what is wrong
rc, out, err = run('no/such/folder')
if rc != 1 or 'no such file' not in err: fail('a missing folder must exit 1: rc %d %r' % (rc, err))
rc, out, err = run('-z', 'tree')
if rc != 2: fail('a wrong option must exit 2: rc %d' % rc)
rc, out, err = run('-x', '-s', 'tree')
if lines_of(out) != [[str(want_total), 'tree']]: fail('-x: %r' % out)
print('du test: ok (the numbers are those of os.stat)')
shutil.rmtree(T, True)
