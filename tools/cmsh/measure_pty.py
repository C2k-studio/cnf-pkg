# measure_pty.py CMSH: the terminal cases of cmsh (CM-1): Tab, history keys, !!, Ctrl-R, Ctrl-Z, jobs, in a pty. Read only. Run: python3 tools/cmsh/measure_pty.py PATH-OF-A-BUILT-CMSH
import os, pty, sys, time, select, tempfile, re
CM = sys.argv[1]
T = tempfile.mkdtemp(); os.makedirs(T + '/home'); os.makedirs(T + '/work/alpha_dir'); open(T + '/work/alpha_file.txt', 'w').write('x')
env = dict(os.environ, HOME=T + '/home', TERM='xterm', PATH=os.environ['PATH'])
def session(steps, settle=0.6):
    pid, fd = pty.fork()
    if pid == 0:
        os.chdir(T + '/work'); os.execve(CM, ['cmsh'], env)
    def drain(t):
        buf = b''; end = time.time() + t
        while time.time() < end:
            r, _, _ = select.select([fd], [], [], 0.1)
            if r:
                try: d = os.read(fd, 4096)
                except OSError: break
                if not d: break
                buf += d
        return buf.decode(errors='replace')
    drain(1.5); out = []
    for s in steps:
        os.write(fd, s); out.append(drain(settle))
    try: os.write(fd, b'\x04')
    except OSError: pass
    return out
def plain(s): return re.sub(r'\x1b\][^\x07]*\x07|\x1b\[[0-9;?]*[A-Za-z]', '', s).replace('\r', '')
res = []
# 1. Tab completes a command name
o = session([b'ech', b'\t'])
res.append(('S2 completion', 'a command: `ech` + Tab becomes `echo`', 'echo' in plain(o[1])))
# 2. Tab completes a file name
o = session([b'cat alpha_f', b'\t'])
res.append(('S2 completion', 'a file: `cat alpha_f` + Tab becomes `alpha_file.txt`', 'alpha_file.txt' in plain(o[1])))
# 3. a second Tab lists the choices when the beginning is shared
o = session([b'cat alp', b'\t', b'\t'])
res.append(('S2 completion', 'common beginning, then a second Tab lists both `alpha_dir` and `alpha_file.txt`', 'alpha_dir' in plain(o[2]) and 'alpha_file.txt' in plain(o[2])))
# 4. nothing matches: nothing is added (the owner: no match = no offer)
o = session([b'cat zzzq', b'\t'])
res.append(('S2 completion', 'no match: the line stays `cat zzzq` and nothing is offered', plain(o[1]).count('zzzq') >= 1 and 'alpha' not in plain(o[1])))
# 5. history: Up recalls the last command
o = session([b'echo first\r', b'echo second\r', b'\x1b[A'])
res.append(('S3 history', 'Up arrow brings back `echo second`', 'echo second' in plain(o[2])))
o = session([b'echo first\r', b'echo second\r', b'\x1b[A', b'\x1b[A'])
res.append(('S3 history', 'two Ups bring back `echo first`', 'echo first' in plain(o[3])))
# 6. !! repeats
o = session([b'echo again\r', b'!!\r'])
res.append(('S3 history', '`!!` runs the last command again (`again` is printed twice)', plain(o[1]).count('again') >= 2))
# 7. Ctrl-R search
o = session([b'echo findme\r', b'echo other\r', b'\x12', b'find'])
res.append(('S3 history', 'Ctrl-R then `find` shows `echo findme`', 'findme' in plain(o[3])))
# 8. history persists across sessions
session([b'echo persist_me\r'])
o = session([b'\x1b[A'])
res.append(('S3 history', 'the history file survives: a NEW session brings back `echo persist_me` with Up', 'persist_me' in plain(o[0])))
# 9. job control keys
o = session([b'sleep 5\r', b'\x1a', b'jobs\r'])
res.append(('S1 job control', 'Ctrl-Z stops `sleep 5` and `jobs` lists it', 'sleep' in plain(o[2]) and ('Stopped' in plain(o[2]) or 'stopped' in plain(o[2]) or '[1]' in plain(o[2]))))
o = session([b'sleep 5 &\r', b'jobs\r', b'fg\r'])
res.append(('S1 job control', '`sleep 5 &` then `jobs` lists it', 'sleep' in plain(o[1])))
y = sum(1 for r in res if r[2])
print('| system | case | pass |\n|---|---|---|')
for g, c, ok in res: print('| %s | %s | **%s** |' % (g, c, 'yes' if ok else 'no'))
print('\nterminal cases: %d of %d pass' % (y, len(res)))
