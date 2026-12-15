# a pretend cmf for the tests of web: runs `web ARGS` on a pseudo terminal and answers ESC ] 7777 ; web ; ... BEL like the app does
import base64, os, pty, re, select, sys, time
web, work, mode, args = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
pid, fd = pty.fork()
if pid == 0:
    os.environ['CMF'] = '1'; os.execv(web, [web] + args)
b64 = lambda t: base64.b64encode(t.encode()).decode()
def say(m): os.write(fd, b'\x1b]7777;' + m.encode() + b'\x07')
buf, text, log = b'', b'', []
plan = {'q': ['q'], 'keys': ['r', 'b', 'f', 's', 'q'], 'closed': ['X'], 'esc': ['\x1b'], 'none': [], 'fetch': ['q'], 'refuse': []}[mode]
t0, sent, key_due = time.time(), False, None
while time.time() - t0 < 30:
    r, _, _ = select.select([fd], [], [], 0.1)
    if fd in r:
        try: d = os.read(fd, 65536)
        except OSError: d = b''
        buf += d
        while True:
            m = re.search(rb'\x1b\]7777;web;([^\x07]*)\x07', buf)
            if not m: break
            text += buf[:m.start()]; buf = buf[m.end():]
            c = m.group(1).decode(); log.append(c)
            if c.startswith('open;') and mode == 'refuse':
                say('web-refused;%s' % b64('not an address that the web window takes')); continue
            if c.startswith('open;'):
                if mode == 'fetch':
                    import urllib.request
                    try: log.append('fetched ' + urllib.request.urlopen(c[5:], timeout=5).read().decode())
                    except Exception as e: log.append('fetch failed: %s' % e)
                time.sleep(0.2)
                if mode == 'closed' or 'bad' in c:
                    pass
                say('web-load;%s;%s' % (b64(c[5:]), b64('My page')))
                say('web-console;log;%s;%s' % (b64('hello from the page'), b64('app.js:3')))
                say('web-console;error;%s;%s' % (b64('bad \x1b[31mred\x1b[0m; and\x07 more'), b64('app.js:9')))
                say('web-error;%s;%s' % (b64('net::ERR_CONNECTION_REFUSED'), b64('http://localhost:9/')))
                say('web-blocked;%s' % b64('tel:123'))
                key_due = time.time() + 0.8          # the keys come after the messages that follow the open (watch;on)
            elif c == 'watch;on':
                for u in ('http://localhost:1/', 'http://localhost:1/app.js', 'http://cdn.example/x.png?a=1;b=2'):
                    say('web-request;GET;%s' % b64(u))
                time.sleep(0.2)
            elif c == 'clear': say('web-cleared')
            elif c in ('reload', 'stop', 'back', 'forward') and plan:
                time.sleep(0.1); k = plan.pop(0); os.write(fd, k.encode())
    if key_due and time.time() >= key_due and plan:
        key_due = None
        k = plan.pop(0)
        if k == 'X': say('web-closed')
        else: os.write(fd, k.encode())
    p, status = os.waitpid(pid, os.WNOHANG)
    if p:
        try:
            while select.select([fd], [], [], 0.2)[0]:
                d = os.read(fd, 65536)
                if not d: break
                buf += d
        except OSError: pass
        while True:                                                  # late data of the pty: the messages in it are messages, not text
            m = re.search(rb'\x1b\]7777;web;([^\x07]*)\x07', buf)
            if not m: break
            text += buf[:m.start()]; buf = buf[m.end():]; log.append(m.group(1).decode())
        text += buf
        print('\n'.join(log)); print('TEXT ' + text.decode(errors='replace').replace('\r', '').replace('\n', ' | ').replace('\x1b', '<ESC>').replace('\x07', '<BEL>'))
        sys.exit(os.waitstatus_to_exitcode(status))
os.kill(pid, 9); print('\n'.join(log)); print('TIMEOUT'); sys.exit(99)
