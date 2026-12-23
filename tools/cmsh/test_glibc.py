# cmsh test: a program built for glibc Linux (its ELF names the loader /lib/ld-linux-aarch64.so.1, which Android does not have).
# The fake program is an ELF header made here with one PT_INTERP entry; the fake loader is a shell script that prints what it got. The expected words are written by hand from TASKS item 20.
import os, shutil, struct, subprocess, sys, tempfile
CM = os.path.abspath(sys.argv[1]); T = tempfile.mkdtemp()
interp = b'/lib/ld-linux-aarch64.so.1\0'
phoff = 64; off = 64 + 56
ehdr = b'\x7fELF' + bytes([2, 1, 1, 0]) + bytes(8) + struct.pack('<HHIQQQIHHHHHH', 3, 183, 1, 0, phoff, 0, 0, 64, 56, 1, 0, 0, 0)
phdr = struct.pack('<IIQQQQQQ', 3, 4, off, 0, 0, len(interp), len(interp), 1)
prog = os.path.join(T, 'fakeclaude'); open(prog, 'wb').write(ehdr + phdr + interp); os.chmod(prog, 0o755)
bad = 0
def check(name, cond, detail=''):
    global bad
    if not cond: bad += 1; print('FAIL', name, detail)
env = dict(os.environ, HOME=T, CNF_HOME=os.path.join(T, 'cnf'))
env.pop('CNF_PREFIX', None)
def run(script, e=None):
    return subprocess.run([CM, '-c', script], env=e or env, capture_output=True, text=True, cwd=T, timeout=30)
# 1. the package glibc is not installed
r = run('./fakeclaude --version')
check('no glibc: the message', r.returncode != 0 and 'needs glibc' in r.stderr and 'cnf install glibc' in r.stderr and '/lib/ld-linux-aarch64.so.1' in r.stderr, r.stderr)
r = run('fakeclaude --version', dict(env, PATH=T + ':' + env['PATH']))
check('no glibc: the message through PATH', 'needs glibc' in r.stderr and 'cnf install glibc' in r.stderr, r.stderr)
# 2. installed: the loader is started by hand
lib = os.path.join(T, 'cnf', 'glibc', 'lib'); os.makedirs(lib)
sh = '/system/bin/sh' if os.path.exists('/system/bin/sh') else (shutil.which('sh') or '/bin/sh')
loader = os.path.join(lib, 'ld-linux-aarch64.so.1')
open(loader, 'w').write('#!%s\necho "LOADER $*"\n' % sh); os.chmod(loader, 0o755)
r = run('./fakeclaude --version two; ./fakeclaude again')
lines = r.stdout.splitlines()
want1 = 'LOADER --library-path %s %s --version two' % (lib, os.path.join(T, 'fakeclaude')) if False else None
check('installed: the loader gets --library-path LIB FILE and the arguments', len(lines) == 2 and lines[0].startswith('LOADER --library-path ' + lib + ' ') and lines[0].endswith('fakeclaude --version two') and lines[1].endswith('fakeclaude again'), r.stdout + r.stderr)
check('the note is said once for a shell', r.stderr.count('running through the glibc loader of cnf') == 1, r.stderr)
r = run('./fakeclaude x')
check('a new shell says it again', 'running through the glibc loader of cnf' in r.stderr, r.stderr)
# 3. a program whose interpreter exists is not touched
ok = os.path.join(T, 'okscript'); open(ok, 'w').write('#!%s\necho plain\n' % sh); os.chmod(ok, 0o755)
r = run('./okscript'); check('a script runs as before', r.stdout == 'plain\n' and 'glibc' not in r.stderr, r.stdout + r.stderr)
# 4. a file that is not an ELF and has no loader
junk = os.path.join(T, 'junk'); open(junk, 'wb').write(b'\x7fELF' + b'\0' * 100); os.chmod(junk, 0o755)
r = run('./junk'); check('a broken ELF gets an error, not a glibc hint', r.returncode != 0 and 'needs glibc' not in r.stderr, r.stderr)
if bad: print('cmsh glibc test: %d checks failed' % bad); sys.exit(1)
print('cmsh glibc test: ok')
shutil.rmtree(T, True)
