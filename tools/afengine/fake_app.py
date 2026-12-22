#!/usr/bin/env python3
"""afengine play SONG in a pretend cmf (a pseudo terminal): the window opens (480 x 180), the app plays the song (audio;play), answers audio;pos like the
app does (pos;MS;STATE;LENGTH), a tap on a button or on the bar reaches the app as audio;pause / resume / seek / stop, and the end of the song ends the program.
Usage: fake_app.py JVP4 SONG PLAN     PLAN: tap-pause tap-play tap-bar tap-back tap-forward tap-stop key-space key-q end"""
import os, pty, re, select, sys, tempfile, time

W, H = 480, 180
LEN = 180000

def main(afengine, song, plan, timeout=40):
    work = tempfile.mkdtemp()
    pid, fd = pty.fork()
    if pid == 0:
        os.environ['TMPDIR'] = work; os.environ['CMF'] = '1'
        os.execv(afengine, [afengine, 'play', song])
    def say(m): os.write(fd, b'\x1b]7777;' + m.encode() + b'\x07')
    buf, text, log = b'', b'', []
    pos, state, playing = 0, 1, False
    t0, last_pos_t = time.time(), time.time()
    pics, steps, step_due = 0, list(plan.split()), time.time() + 1.0
    while time.time() - t0 < timeout:
        # the time goes on while the song plays
        now = time.time()
        if playing and state == 1: pos += int((now - last_pos_t) * 1000)
        last_pos_t = now
        if pos >= LEN and state == 1: state = 0
        r, _, _ = select.select([fd], [], [], 0.05)
        if fd in r:
            try: d = os.read(fd, 65536)
            except OSError: d = b''
            buf += d
            while True:
                m = re.search(rb'\x1b\]7777;(gfx|audio);([^\x07]*)\x07', buf)
                if not m: break
                text += buf[:m.start()]; buf = buf[m.end():]
                kind, c = m.group(1).decode(), m.group(2).decode()
                if kind == 'gfx':
                    if c.startswith('open;'): log.append('open ' + ' '.join(c.split(';')[1:3]))
                    elif c == 'present': pics += 1
                    elif c == 'close': log.append('gfx-close')
                else:
                    if c.startswith('play;'): log.append('play ' + os.path.basename(c[5:])); playing, state, pos = True, 1, 0
                    elif c == 'pause': log.append('pause'); state = 2
                    elif c == 'resume': log.append('resume'); state = 1
                    elif c.startswith('seek;'): log.append('seek ' + c[5:]); pos = int(c[5:])
                    elif c == 'stop': log.append('stop'); playing, state = False, 0
                    elif c == 'pos': say('pos;%d;%d;%d' % (pos, state, LEN if playing else 0))
        if steps and pics >= 2 and time.time() >= step_due and (playing or steps[0] in ('tap-play', 'key-q')):
            s = steps.pop(0); step_due = time.time() + 0.8
            if s == 'tap-pause' or s == 'tap-play': say('touch;D;192;130;0'); say('touch;U;192;130;0')
            elif s == 'tap-bar': say('touch;D;240;76;0'); say('touch;U;240;76;0')
            elif s == 'tap-back': say('touch;D;84;130;0'); say('touch;U;84;130;0')
            elif s == 'tap-forward': say('touch;D;408;130;0'); say('touch;U;408;130;0')
            elif s == 'tap-stop': say('touch;D;300;130;0'); say('touch;U;300;130;0')
            elif s == 'key-space': os.write(fd, b' ')
            elif s == 'key-q': os.write(fd, b'q')
            elif s == 'end': pos = LEN - 100
        p, status = os.waitpid(pid, os.WNOHANG)
        if p:
            try:
                while select.select([fd], [], [], 0.2)[0]:
                    d = os.read(fd, 65536)
                    if not d: break
                    buf += d
            except OSError: pass
            for m in re.finditer(rb'\x1b\]7777;(gfx|audio);([^\x07]*)\x07', buf):
                c = m.group(2).decode()
                if c == 'close': log.append('gfx-close')
                elif c == 'stop': log.append('stop')
            print('\n'.join(log)); print('PICTURES %d' % pics); print('EXIT %d' % os.waitstatus_to_exitcode(status)); return
    os.kill(pid, 9); print('\n'.join(log)); print('TIMEOUT'); sys.exit(99)

main(sys.argv[1], sys.argv[2], sys.argv[3])
