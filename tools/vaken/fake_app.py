# a pretend cmf for the tests of vaken: it takes the picture (the file named in gfx;open), tells what is in it, and does what a person does
import hashlib, os, pty, re, select, sys, time
vaken, work, mode, args = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
pid, fd = pty.fork()
if pid == 0:
    os.environ['TMPDIR'] = work; os.environ['CMF'] = '1'; os.execv(vaken, [vaken] + args)
def say(m): os.write(fd, b'\x1b]7777;' + m.encode() + b'\x07')
buf, text, log, opened, shown = b'', b'', [], None, 0
# what the person does after each picture
plans = {'one': ['q'],
         'turn': [[('touch;D;100;100;0'), ('touch;M;160;100;0'), ('touch;M;220;110;0'), ('touch;U;220;110;0')], 'w', 'w', 'q'],
         'pinch': [[('touch;D;100;100;0'), ('touch;D;200;100;1'), ('touch;M;60;100;0'), ('touch;M;240;100;1'), ('touch;U;60;100;0'), ('touch;U;240;100;1')], 'q'],
         'keys': ['\x1b[C', '+', '-', 'r', 'q'], 'cross': [['gfx-closed']]}
plan = list(plans[mode])
t0, key_due = time.time(), None
def picture(path, w, h):
    d = open(path, 'rb').read()
    nonbg = 0                                   # the dots that are not like the first dot of their row (the background is a gradient from top to bottom)
    for y in range(h):
        row = d[y * w * 4:(y + 1) * w * 4]; base = row[:4]
        nonbg += sum(1 for i in range(0, len(row), 4) if row[i:i + 4] != base)
    return hashlib.md5(d).hexdigest()[:8], nonbg, len(d) == w * h * 4
while time.time() - t0 < 40:
    r, _, _ = select.select([fd], [], [], 0.1)
    if fd in r:
        try: d = os.read(fd, 65536)
        except OSError: d = b''
        buf += d
        while True:
            m = re.search(rb'\x1b\]7777;gfx;([^\x07]*)\x07', buf)
            if not m: break
            text += buf[:m.start()]; buf = buf[m.end():]
            c = m.group(1).decode()
            if c.startswith('open;'):
                _, w, h, path = c.split(';', 3); opened = (int(w), int(h), path); log.append('open %s %s' % (w, h))
            elif c == 'present':
                w, h, path = opened; hs, nb, ok = picture(path, w, h)
                log.append('present %s nonbg=%d %s' % (hs, nb, 'size-ok' if ok else 'SIZE-BAD'))
                shown += 1; key_due = time.time() + 0.5
            elif c == 'close': log.append('close'); opened = None
    if key_due and time.time() >= key_due and plan:
        key_due = None; step = plan.pop(0)
        if isinstance(step, list):
            for s in step: say(s); time.sleep(0.05)
        else: os.write(fd, step.encode())
    p, status = os.waitpid(pid, os.WNOHANG)
    if p:
        try:
            while select.select([fd], [], [], 0.2)[0]:
                d = os.read(fd, 65536)
                if not d: break
                buf += d
        except OSError: pass
        for m in re.finditer(rb'\x1b\]7777;gfx;([^\x07]*)\x07', buf):          # late data of the pty: a message in it is a message, not text
            if m.group(1) == b'close': log.append('close')
        text += re.sub(rb'\x1b\][^\x07]*\x07', b'', buf)
        print('\n'.join(log)); print('TEXT ' + text.decode(errors='replace').replace('\r', '').replace('\n', ' | '))
        sys.exit(os.waitstatus_to_exitcode(status))
os.kill(pid, 9); print('\n'.join(log)); print('TIMEOUT'); sys.exit(99)
