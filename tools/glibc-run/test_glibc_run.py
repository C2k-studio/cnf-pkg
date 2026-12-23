# glibc-run test: a fake loader (a shell script that prints what it got) stands for the glibc loader of the package; the expected words are written by hand
import os, shutil, subprocess, sys, tempfile
G = os.path.abspath(sys.argv[1]); T = tempfile.mkdtemp()
dirp = os.path.join(T, 'glibc'); lib = os.path.join(dirp, 'lib'); os.makedirs(lib)
sh = '/system/bin/sh' if os.path.exists('/system/bin/sh') else (shutil.which('sh') or '/bin/sh')
open(os.path.join(lib, 'ld-linux-aarch64.so.1'), 'w').write('#!%s\necho "LOADER $*"\nexit 7\n' % sh); os.chmod(os.path.join(lib, 'ld-linux-aarch64.so.1'), 0o755)
prog = os.path.join(T, 'prog'); open(prog, 'wb').write(b'not run'); os.chmod(prog, 0o755)
bad = 0
def check(n, c, d=''):
    global bad
    if not c: bad += 1; print('FAIL', n, d)
env = dict(os.environ, CNF_HOME=T)
env.pop('CNF_PREFIX', None)
def run(*a, e=None): return subprocess.run([G, *a], capture_output=True, text=True, env=e or env, cwd=T, timeout=30)
r = run(prog, 'a', 'b c'); check('the loader gets --library-path, the program and the words', r.stdout == 'LOADER --library-path %s %s a b c\n' % (lib, prog), r.stdout + r.stderr)
check('the exit code is the one of the program', r.returncode == 7, str(r.returncode))
r = run('--dir', dirp, prog); check('--dir', r.stdout.startswith('LOADER --library-path ' + lib), r.stdout + r.stderr)
r = run('prog', 'x', e=dict(env, PATH=T + ':' + env['PATH'])); check('a name is looked up in PATH', r.stdout.endswith('/prog x\n'), r.stdout + r.stderr)
r = run('nosuchprogram'); check('a program that is not there', r.returncode == 1 and 'not found' in r.stderr, r.stderr)
r = run(prog, e=dict(env, CNF_HOME=os.path.join(T, 'empty'))); check('no package: the message', r.returncode == 1 and 'cnf install glibc' in r.stderr, r.stderr)
r = run(); check('no words exits 2', r.returncode == 2)
r = run('--nope'); check('a wrong option exits 2', r.returncode == 2)
check('version', run('--version').stdout.startswith('glibc-run '))
check('help width', all(len(l) <= 38 for l in run('--help').stdout.splitlines()))
check('words', run('--words').stdout.startswith('# glibc-run '))
if bad: print('glibc-run test: %d checks failed' % bad); sys.exit(1)
print('glibc-run test: ok')
shutil.rmtree(T, True)
