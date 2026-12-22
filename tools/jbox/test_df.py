# test_df.py JBOX: `jbox df` against the system df (which is another program: its numbers are the outside check) and the words of POSIX (the header of -P).
import subprocess, sys, shutil
J = sys.argv[1]
def run(cmd): r = subprocess.run(cmd, capture_output=True, text=True); return r.returncode, r.stdout, r.stderr
def fail(m): print('jbox df test:', m); sys.exit(1)
rc, out, err = run([J, 'df', '-P', '/data'])
lines = out.strip().split('\n')
if lines[0].split() != ['Filesystem', '1024-blocks', 'Used', 'Available', 'Capacity', 'Mounted', 'on']: fail('the header of -P: %r' % lines[0])      # POSIX 2018, df: the heading of the portable format
rc, out, err = run([J, 'df', '/data'])
if rc != 0 or out.split('\n')[0].split() != ['Filesystem', '1K-blocks', 'Used', 'Available', 'Use%', 'Mounted', 'on']: fail('the header: %r %r' % (out, err))
mine = out.strip().split('\n')[1].split()
if shutil.which('df'):
    rc, ref, err = run(['df', '-k', '/data'])
    theirs = ref.strip().split('\n')[1].split()
    if mine[0] != theirs[0] or mine[1] != theirs[1] or mine[-1] != theirs[-1]: fail('filesystem, size or mount differ: %r %r' % (mine, theirs))
    for i in (2, 3):
        a, b = int(mine[i]), int(theirs[i])
        if abs(a - b) > max(64, b // 100): fail('used / available differ by more than 1%%: %r %r' % (mine, theirs))
    if abs(int(mine[4].rstrip('%')) - int(theirs[4].rstrip('%'))) > 1: fail('Use%% differs: %r %r' % (mine, theirs))
    rc, out, _ = run([J, 'df'])
    rc2, ref, _ = run(['df', '-k'])
    mine_n = len(out.strip().split('\n')); their_n = len(ref.strip().split('\n'))
    if mine_n < 2 or their_n < 2: fail('no list of file systems')
rc, out, _ = run([J, 'df', '-T', '/data'])
if out.split('\n')[0].split()[:2] != ['Filesystem', 'Type']: fail('-T: %r' % out)
rc, out, _ = run([J, 'df', '-h', '/data'])
h = out.split('\n')[0].split()
if h[:5] != ['Filesystem', 'Size', 'Used', 'Avail', 'Use%']: fail('-h header: %r' % out)
if not out.strip().split('\n')[1].split()[1][-1] in 'KMGT': fail('-h units: %r' % out)
rc, out, err = run([J, 'df', '/no/such/path'])
if rc != 1 or 'No such file or directory' not in err: fail('a missing operand must exit 1: %d %r' % (rc, err))
rc, out, err = run([J, 'df', '-z'])
if rc != 2: fail('a wrong option must exit 2: %d' % rc)
print('jbox df test: ok')
