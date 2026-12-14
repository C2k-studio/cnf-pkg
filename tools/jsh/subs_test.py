#!/usr/bin/env python3
# subs_test.py JSH: the grey guess of the words after `ex`: from the list that ex itself gives (`cnf words`), and a full list when there is no ex.
import os, pty, re, select, sys, time, tempfile
jsh = sys.argv[1]
def typed(line, path, home):
    pid, fd = pty.fork()
    if pid == 0:
        os.environ.update({'HOME': home, 'PATH': path}); os.chdir(home); os.execv(jsh, ['jsh'])
    def pump(t):
        end = time.time() + t; got = b''
        while time.time() < end:
            r, _, _ = select.select([fd], [], [], 0.05)
            if r:
                try: got += os.read(fd, 4096)
                except OSError: break
        return got
    pump(1.0)
    for c in line: os.write(fd, c.encode()); last = pump(0.25)
    last += pump(0.4)
    os.kill(pid, 9)
    grey = re.findall(rb'\x1b\[38;2;110;110;110m([^\x1b]*)\x1b\[0m', last)
    return grey[-1].decode() if grey else ''
def check(what, got, want):
    if got != want: print('subs test: %s: the guess is %r, wanted %r' % (what, got, want)); sys.exit(1)
empty = tempfile.mkdtemp(); fake = tempfile.mkdtemp()
check('no ex here: popup', typed('ex pop', empty, tempfile.mkdtemp()), 'up')
check('no ex here: toast', typed('ex toa', empty, tempfile.mkdtemp()), 'st')
open(fake + '/ex', 'w').write('#!/system/bin/sh\n[ "$1" = words ] && printf "install\\nfreshword\\nlist\\nupdate\\ntools\\ndoctor\\nsearch\\n"\n'); os.chmod(fake + '/ex', 0o755)
check('a word that only the new ex has', typed('ex fresh', fake + ':/system/bin', tempfile.mkdtemp()), 'word')
old = tempfile.mkdtemp()
open(old + '/ex', 'w').write('#!/system/bin/sh\necho "ex: no command words (cnf help)"\n'); os.chmod(old + '/ex', 0o755)
check('an older ex without words', typed('ex pop', old + ':/system/bin', tempfile.mkdtemp()), 'up')
print('subs test: ok')
