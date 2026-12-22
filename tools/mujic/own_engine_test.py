# own_engine_test.py MUJIC: outside the Jaric app, mujic plays FLAC and WAV with our own engine (afengine) and never with another player; for another format it says what is missing.
# A pretend afengine and a pretend mpv in a folder of their own write their words into a log; PATH holds only that folder.
import os, pty, select, sys, tempfile, time

m = os.path.abspath(sys.argv[1])
T = tempfile.mkdtemp()
bind = os.path.join(T, 'bin'); music = os.path.join(T, 'music'); os.makedirs(bind); os.makedirs(music)
log = os.path.join(T, 'log')
for name in ('afengine', 'mpv'):
    p = os.path.join(bind, name)
    open(p, 'w').write('#!/bin/sh\necho "%s $@" >> %s\nsleep 20\n' % (name, log))
    os.chmod(p, 0o755)
for f in ('alpha.flac', 'bravo.wav', 'charlie.mp3'):
    open(os.path.join(music, f), 'wb').write(b'x' * 64)


def run(args, path):
    pid, fd = pty.fork()
    if pid == 0:
        os.environ.pop('JARIC', None)
        os.environ.update(MUJIC_DIR=music, PATH=path, TERM='xterm')
        os.execv(m, [m] + args)
    out = b''
    end = time.time() + 3
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.2)
        if r:
            try:
                d = os.read(fd, 4096)
            except OSError:
                break
            if not d:
                break
            out += d
    try:
        os.write(fd, b'q')
        time.sleep(0.3)
        os.waitpid(pid, os.WNOHANG)
    except ChildProcessError:
        pass
    return out.decode(errors='replace')


def logged():       # the first call only: when a song ends mujic goes on to the next one
    return (open(log).read().split('\n')[0] + '\n') if os.path.exists(log) and open(log).read() else ''


def fresh():
    if os.path.exists(log):
        os.remove(log)


fresh(); run(['play', 'alpha.flac'], bind); got = logged()
assert 'afengine play --no-window' in got and got.rstrip().endswith('alpha.flac') and 'mpv' not in got, ('flac must go to afengine', got)
fresh(); run(['play', 'bravo.wav'], bind); got = logged()
assert 'afengine play --no-window' in got and 'mpv' not in got, ('wav must go to afengine', got)
fresh(); run(['play', 'charlie.mp3'], bind); got = logged()
assert got.startswith('mpv ') and 'afengine' not in got, ('mp3 goes to the player that reads it', got)
only = os.path.join(T, 'only'); os.makedirs(only)
p = os.path.join(only, 'afengine'); open(p, 'w').write('#!/bin/sh\necho "afengine $@" >> %s\n' % log); os.chmod(p, 0o755)
fresh(); out = run(['play', 'charlie.mp3'], only); got = logged()
assert got == '' and 'afengine plays FLAC and WAV' in out, ('mp3 with only afengine: the message, no call', got, out[-300:])
print('mujic own engine test: ok')
