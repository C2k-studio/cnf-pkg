# test_hostile.py CNF: a package file built to do harm is refused and nothing is written outside the prefix (security, owner 2026-12-23).
# The packages are made here by hand with tarfile (the expected result is "refused, nothing outside", from the rules of CNF-PKG-SYSTEM.md section 3: only what META lists and checks is installed).
import hashlib, io, os, subprocess, sys, tarfile, tempfile
E = os.path.abspath(sys.argv[1]); T = tempfile.mkdtemp()
env = dict(os.environ, CNF_HOME=os.path.join(T, 'home'), CNF_PREFIX=os.path.join(T, 'prefix'))
bad = 0
def fail(m):
    global bad; bad += 1; print('FAIL', m)
def pkg(name, entries, listed=('bin/ok',)):
    meta = 'name %s\nversion 1\nplatform linux-arm64\ndepends \n' % name
    data = b'ok\n'
    for p in listed: meta += 'file %s %s\n' % (hashlib.sha256(data).hexdigest(), p)
    path = os.path.join(T, name + '.cnfpkg')
    with tarfile.open(path, 'w:gz') as t:
        def add(n, content=None, link=None):
            ti = tarfile.TarInfo(n)
            if link: ti.type = tarfile.SYMTYPE; ti.linkname = link; t.addfile(ti)
            else: ti.size = len(content); ti.mode = 0o644; t.addfile(ti, io.BytesIO(content))
        add('META', meta.encode())
        add('files/bin/ok', data)
        for n, content, link in entries: add(n, content, link)
    return path
def run(f): return subprocess.run([E, 'install', f], capture_output=True, text=True, env=env, cwd=T)
out = os.path.join(T, 'outside'); os.makedirs(out)
# 1. a link out of the folder, then a file through it
r = run(pkg('evil1', [('files/l', None, '../../../../outside'), ('files/l/pwn', b'x', None)]))
if r.returncode == 0: fail('a file through a link was installed')
if os.path.exists(os.path.join(out, 'pwn')): fail('a file was written outside through a link')
# 2. a file that META does not list
r = run(pkg('evil2', [('files/bin/extra', b'unchecked', None)]))
if r.returncode == 0 or os.path.exists(os.path.join(T, 'prefix/bin/extra')): fail('a file that META does not list was installed')
# 3. a link inside files/ (could point anywhere)
r = run(pkg('evil3', [('files/bin/lnk', None, '/etc/passwd')]))
if r.returncode == 0 or os.path.lexists(os.path.join(T, 'prefix/bin/lnk')): fail('a link in a package was installed')
# 4. a path with .. in META
r = run(pkg('evil4', [], listed=('bin/ok', '../x')))
if r.returncode == 0: fail('a .. path in META was accepted')
# 5. a good package still installs
r = run(pkg('good', []))
if r.returncode != 0 or not os.path.exists(os.path.join(T, 'prefix/bin/ok')): fail('a good package was refused: ' + r.stderr)
if bad: print('cnf hostile test: %d failures' % bad); sys.exit(1)
print('cnf hostile test: ok (4 hostile packages refused, a good one installed)')
