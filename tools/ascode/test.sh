#!/bin/sh
# ascode with a scripted model: the tools, the modes ask / read / auto, the edit that must be unique, help lines of at most 38 characters
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
"$PWD/_out/ascode" --help 2>&1 | grep -q "Examples" || { echo "ascode test: --help has examples"; exit 1; }
[ "$(./_out/ascode --version)" = "ascode $(cat VERSION)" ] || { echo "ascode test: --version differs from VERSION"; exit 1; }
./_out/ascode --words | head -1 | grep -q "^# ascode $(cat VERSION)$" || { echo "ascode test: --words: the first line is not # ascode VERSION"; exit 1; }
long=$(./_out/ascode --help | awk 'length($0) > 38' | wc -l)
[ "$long" = 0 ] || { echo "ascode test: a line of --help is longer than 38 characters"; exit 1; }
A="$PWD/_out/ascode"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cd "$T"
cat > s.txt <<'S'
tool write a.txt | one two\nthree two\n
tool edit a.txt | two | 2
tool edit a.txt | one | 1
tool run echo hi
done
S
# auto: the changes inside the folder are done; "two" is in the file twice, so that edit is refused as a guess
"$A" --model mock:s.txt --mode auto go > out.txt 2>&1 </dev/null
[ "$(cat a.txt)" = "$(printf '1 two\nthree two')" ] || { echo "ascode test: auto changed the file wrongly: $(cat a.txt)"; exit 1; }
grep -q "2 times" out.txt || { echo "ascode test: a second place must be refused"; exit 1; }
grep -q "^hi" out.txt || { echo "ascode test: run gave no output"; exit 1; }
# read: nothing is changed
rm a.txt
"$A" --model mock:s.txt --mode read go > out2.txt 2>&1 </dev/null
[ ! -f a.txt ] || { echo "ascode test: read mode wrote a file"; exit 1; }
grep -q "refused (mode read)" out2.txt || { echo "ascode test: no refusal in read mode"; exit 1; }
# ask: the person says y to the write and n to the next change
printf 'y\nn\nn\nn\n' | "$A" --model mock:s.txt --mode ask go > out3.txt 2>&1
[ -f a.txt ] || { echo "ascode test: ask y did not write"; exit 1; }
[ "$(cat a.txt)" = "$(printf 'one two\nthree two')" ] || { echo "ascode test: ask n changed the file: $(cat a.txt)"; exit 1; }
HOME="$T/nokey" "$A" --mode auto go >/dev/null 2>&1 </dev/null && { echo "ascode test: no key must fail"; exit 1; }
# the model claude against a server on this machine: a tool is asked, done, its result sent back with the answer of the model unchanged
cat > srv.py <<'PY'
import http.server, json, sys
log = open('req.log', 'a')
class H(http.server.BaseHTTPRequestHandler):
    n = 0
    def answer(s, out):
        b = json.dumps(out).encode()
        s.send_response(200); s.send_header('content-type', 'application/json'); s.send_header('content-length', str(len(b))); s.end_headers(); s.wfile.write(b)
    def do_GET(s):
        log.write(json.dumps({'path': s.path, 'headers': {k.lower(): v for k, v in s.headers.items()}}) + '\n'); log.flush()
        s.answer({'data': [{'id': 'vendor/small-model'}, {'id': 'vendor/big-model'}, {'id': 'other/model-z'}]})
    def do_POST(s):
        body = s.rfile.read(int(s.headers['content-length'])).decode()
        if s.path.endswith('/chat/completions'):
            j = json.loads(body)
            log.write(json.dumps({'path': s.path, 'headers': {k.lower(): v for k, v in s.headers.items()}, 'body': j}) + '\n'); log.flush()
            if j['model'] == 'vendor/poor' and not 0 < j.get('max_tokens', 99999) <= 7537:
                b = b'{"error":{"message":"This request requires more credits, or fewer max_tokens. You requested up to 32768 tokens, but can only afford 7537. To increase, visit the site"}}'
                s.send_response(402); s.send_header('content-length', str(len(b))); s.end_headers(); s.wfile.write(b); return
            lm = j['messages'][-1]
            if lm['role'] == 'user' and lm['content'].startswith('tool:'):
                _, tn, ta = lm['content'].split(':', 2)
                s.answer({'choices': [{'finish_reason': 'tool_calls', 'message': {'role': 'assistant', 'content': None, 'tool_calls': [{'id': 'call_t', 'type': 'function', 'function': {'name': tn, 'arguments': ta}}]}}]}); return
            if j['messages'][-1]['content'] == 'plain' or j['model'] == 'vendor/poor':
                s.answer({'choices': [{'finish_reason': 'stop', 'message': {'role': 'assistant', 'content': 'plain done'}}]}); return
            if j['messages'][-1]['role'] == 'user' and 'write' in j['messages'][-1]['content']:
                s.answer({'choices': [{'finish_reason': 'tool_calls', 'message': {'role': 'assistant', 'content': None, 'tool_calls': [{'id': 'call_9', 'type': 'function', 'function': {'name': 'write', 'arguments': json.dumps({'path': 'oa.txt', 'content': 'from {"oa"}\n'})}}]}}]})
            else:
                s.answer({'choices': [{'finish_reason': 'stop', 'message': {'role': 'assistant', 'content': 'oa done'}}]})
            return
        log.write(json.dumps({'headers': {k.lower(): v for k, v in s.headers.items()}, 'body': json.loads(body)}) + '\n'); log.flush()
        if '"boom"' in body.split('"messages"')[1]:
            b = b'{"type":"error","error":{"message":"overloaded"}}'
            s.send_response(529); s.send_header('content-length', str(len(b))); s.end_headers(); s.wfile.write(b); return
        H.n += 1
        if H.n == 1:
            out = {'stop_reason': 'tool_use', 'content': [{'type': 'thinking', 'thinking': '', 'signature': 'abc=='},
                   {'type': 'text', 'text': 'I will write it.'}, {'type': 'tool_use', 'id': 'tu_1', 'name': 'write', 'input': {'path': 'made.txt', 'content': 'hi \u0e2a\n"q"\n'}}]}
        else:
            out = {'stop_reason': 'end_turn', 'content': [{'type': 'text', 'text': 'done: made.txt'}]}
        b = json.dumps(out).encode()
        s.send_response(200); s.send_header('content-type', 'application/json'); s.send_header('content-length', str(len(b))); s.end_headers(); s.wfile.write(b)
    def log_message(s, *a): pass
srv = http.server.HTTPServer(('127.0.0.1', 0), H)
open('port', 'w').write(str(srv.server_port)); srv.serve_forever()
PY
python3 srv.py & SRV=$!; trap 'kill $SRV 2>/dev/null; rm -rf "$T"' EXIT
for i in 1 2 3 4 5 6 7 8 9 10; do [ -s port ] && break; sleep 0.3; done
ASCODE_API_URL="http://127.0.0.1:$(cat port)/v1/messages" ANTHROPIC_API_KEY=test-key-123 "$A" --mode auto "write a file" > out4.txt 2>&1 </dev/null || { echo "ascode test: claude: $(cat out4.txt)"; exit 1; }
grep -q "done: made.txt" out4.txt || { echo "ascode test: claude answer: $(cat out4.txt)"; exit 1; }
grep -q "test-key-123" out4.txt && { echo "ascode test: the key was printed"; exit 1; }
python3 - <<'PY' || { echo "ascode test: the requests"; exit 1; }
import json
r = [json.loads(l) for l in open('req.log')]
a, b = r[0], r[1]
assert a['headers']['x-api-key'] == 'test-key-123' and a['headers']['anthropic-version'] and 'server-side-fallback' in a['headers']['anthropic-beta']
assert a['body']['model'] == 'claude-opus-5-5' and a['body']['fallbacks'] == 'default' and a['body']['max_tokens'] == 16000
assert [t['name'] for t in a['body']['tools']] == ['read', 'list', 'search', 'write', 'edit', 'run', 'glob']
m = b['body']['messages']
assert [x['role'] for x in m] == ['user', 'assistant', 'user'], m
assert m[1]['content'][0] == {'type': 'thinking', 'thinking': '', 'signature': 'abc=='}, m[1]
assert m[1]['content'][2]['input'] == {'path': 'made.txt', 'content': 'hi \u0e2a\n"q"\n'}, m[1]
assert m[2]['content'][0]['tool_use_id'] == 'tu_1' and m[2]['content'][0]['content'] == 'wrote made.txt' and 'is_error' not in m[2]['content'][0], m[2]
assert open('made.txt', encoding='utf-8').read() == 'hi \u0e2a\n"q"\n'
PY
# the session: no key yet (it is asked, not shown, saved for the person only), a talk of several turns, commands, an error that leaves no trace
: > req.log
ASCODE_API_URL="http://127.0.0.1:$(cat port)/v1/messages" A="$A" python3 - <<'PY' || { echo "ascode test: the session"; exit 1; }
import os, pty, select, time, json, stat, fcntl, termios, struct
home = os.path.abspath('h2'); os.mkdir(home)
pid, fd = pty.fork()
if pid == 0:
    env = dict(os.environ, HOME=home); env.pop('ANTHROPIC_API_KEY', None)
    os.execve(os.environ['A'], ['ascode'], env)
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', 30, 40, 0, 0))
out = b''
def want(text, t=10):
    global out
    end = time.time() + t
    while text.encode() not in out:
        r, _, _ = select.select([fd], [], [], max(0, end - time.time()))
        if not r: raise SystemExit('no %r in %r' % (text, out[-600:]))
        try: out += os.read(fd, 4096)
        except OSError: raise SystemExit('ascode ended while waiting for %r: %r' % (text, out[-600:]))
    seen = out; out = out.split(text.encode(), 1)[1]; return seen
def send(t): time.sleep(0.2); os.write(fd, t.encode() + b'\r')
want('who answers'); want('number or name'); send('claude')
want('API key'); want('key: ')
send(''); want('nothing came'); want('key: ')                       # an Enter by mistake does not leave
send('\x1b[200~ sk-ant-pasted-777 \x1b[201~')
first = want('\n\r> \x1b[J')
assert b'pasted-777' not in first, 'the key was shown'
assert b'*****' in first, 'nothing shows that the key arrived'
assert b'claude-opus-5-5' in first and b'/help' in first, first
k = home + '/.config/ascode/key'
assert open(k).read() == 'sk-ant-pasted-777\n' and stat.S_IMODE(os.stat(k).st_mode) == 0o600, oct(os.stat(k).st_mode)
send('hello'); want('done: made.txt'); want('\n\r> \x1b[J')
send('boom'); want('529'); want('\n\r> \x1b[J')
send('again'); want('done: made.txt'); want('\n\r> \x1b[J')
send('/help'); h = want('/exit'); want('\n\r> \x1b[J')
import re
assert all(len(re.sub(r'\x1b\[[0-9;?]*[A-Za-z]', '', l)) <= 40 for l in h.decode(errors='replace').split('\r\n')[1:]), h
send('/model claude-haiku-5-5'); want('claude-haiku-5-5'); want('\n\r> \x1b[J')
send('small'); want('done: made.txt'); want('\n\r> \x1b[J')
send('/mode read'); want('mode: read'); want('\n\r> \x1b[J')
send('/nothing'); want('/help'); want('\n\r> \x1b[J')
send('/exit')
_, st = os.waitpid(pid, 0)
assert os.waitstatus_to_exitcode(st) == 0
r = [json.loads(l)['body'] for l in open('req.log')]
texts = lambda b: [m['content'] for m in b['messages'] if m['role'] == 'user' and isinstance(m['content'], str)]
assert texts(r[-2]) == ['hello', 'again'], texts(r[-2])
assert texts(r[-1]) == ['small'] and r[-1]['model'] == 'claude-haiku-5-5', r[-1]
PY
# q leaves the question of the key; nothing is saved
HOME="$T/h3" A="$A" python3 - <<'PY' || { echo "ascode test: leaving the question of the key"; exit 1; }
import os, pty, time
pid, fd = pty.fork()
if pid == 0:
    env = dict(os.environ); env.pop('ANTHROPIC_API_KEY', None)
    os.execve(os.environ['A'], ['ascode', 'claude'], env)          # a provider named: straight to its key
out = b''
while b'key: ' not in out: out += os.read(fd, 4096)
time.sleep(0.2); os.write(fd, b'q\r')
while True:
    try: c = os.read(fd, 4096)
    except OSError: break
    if not c: break
    out += c
assert os.waitpid(pid, 0)[1] != 0 and not os.path.exists(os.environ['HOME'] + '/.config/ascode/key'), out
assert all(len(l) <= 40 for l in out.decode().split('\r\n')), out
PY
# a piped talk ends at the end of the input
printf '/exit\n' | HOME="$T/h2" "$A" > out5.txt 2>&1 || { echo "ascode test: piped: $(cat out5.txt)"; exit 1; }
printf '' | HOME="$T/h2" timeout 10 "$A" > out5.txt 2>&1 || { echo "ascode test: the end of the input"; exit 1; }
# another provider (chat completions): chosen in the setup, its models listed, a tool done, the result sent back
: > req.log
OA="http://127.0.0.1:$(cat port)/v1" A="$A" python3 - <<'PY' || { echo "ascode test: another provider"; exit 1; }
import os, pty, select, time, json
home = os.path.abspath('h4'); os.mkdir(home)
pid, fd = pty.fork()
if pid == 0:
    env = dict(os.environ, HOME=home); env.pop('ANTHROPIC_API_KEY', None); env.pop('ASCODE_API_KEY', None)
    os.execve(os.environ['A'], ['ascode', '--mode', 'auto'], env)
out = b''
def want(text, t=10):
    global out
    end = time.time() + t
    while text.encode() not in out:
        r, _, _ = select.select([fd], [], [], max(0, end - time.time()))
        if not r: raise SystemExit('no %r in %r' % (text, out[-700:]))
        try: out += os.read(fd, 4096)
        except OSError: raise SystemExit('ascode ended while waiting for %r: %r' % (text, out[-700:]))
    seen = out.split(text.encode(), 1)[0] + text.encode(); out = out.split(text.encode(), 1)[1]; return seen
def send(t): time.sleep(0.2); os.write(fd, t.encode() + b'\r')
menu = want('number or name'); assert b'openrouter' in menu and b'custom' in menu, menu
send('custom'); want('address: '); send(os.environ['OA']); want('key: '); send('oa-secret-5')
listed = want('q leaves): '); assert b'vendor/small-model' in listed and b'oa-secret-5' not in listed, listed
send('vendor'); some = want('q leaves): '); assert b'other/model-z' not in some, some
send('2'); want('\n\r> \x1b[J')
send('write a file'); want('oa done'); want('\n\r> \x1b[J')
send('/config'); c = want('\n\r> \x1b[J'); assert b'custom' in c and b'oa-secret-5' not in c and b'key      set' in c, c
send('/models other'); m = want('\n\r> \x1b[J'); assert b'other/model-z' in m and b'vendor/big-model' not in m, m
send('/max 900'); want('900'); want('\n\r> \x1b[J')
send('/note always short'); want('\n\r> \x1b[J')
send('again'); want('oa done'); want('\n\r> \x1b[J')
import re
send('/help'); h = want('/exit'); assert all(len(re.sub(r'\x1b\[[0-9;?]*[A-Za-z]', '', l)) <= 40 for l in h.decode(errors='replace').split('\r\n')[1:]), h
want('\n\r> \x1b[J'); send('/exit')
assert os.waitpid(pid, 0)[1] == 0
r = [json.loads(l) for l in open('req.log')]
gets = [x for x in r if x['path'] == '/v1/models']
assert gets and gets[0]['headers']['authorization'] == 'Bearer oa-secret-5', gets
posts = [x for x in r if x['path'] == '/v1/chat/completions']
first, second = posts[0]['body'], posts[1]['body']
assert posts[0]['headers']['authorization'] == 'Bearer oa-secret-5'
assert first['model'] == 'vendor/small-model' and 'max_tokens' not in first, first['model']
assert [t['type'] for t in first['tools']] == ['function'] * 7 and [t['function']['name'] for t in first['tools']] == ['read', 'list', 'search', 'write', 'edit', 'run', 'glob'], first['tools']
assert first['tools'][3]['function']['parameters']['required'] == ['path', 'content']
assert [m['role'] for m in first['messages']] == ['system', 'user']
m = second['messages']
assert [x['role'] for x in m] == ['system', 'user', 'assistant', 'tool'], m
assert m[2]['tool_calls'][0]['id'] == 'call_9' and m[3] == {'role': 'tool', 'tool_call_id': 'call_9', 'content': 'wrote oa.txt'}, m
assert open('oa.txt').read() == 'from {"oa"}\n'
last = posts[-1]['body']
assert last['max_tokens'] == 900 and 'always short' in last['messages'][0]['content'], last['messages'][0]
cfg = open(home + '/.config/ascode/config').read()
assert 'provider = custom' in cfg and 'model.custom = vendor/small-model' in cfg and 'oa-secret' not in cfg, cfg
assert open(home + '/.config/ascode/key.custom').read() == 'oa-secret-5\n'
PY
HOME="$T/h4" "$A" --mode auto "one task" > out6.txt 2>&1 </dev/null && grep -q "oa done" out6.txt || { echo "ascode test: one task with the saved provider: $(cat out6.txt)"; exit 1; }
out=$(HOME="$T/h5" ASCODE_API_KEY=zz "$A" --provider custom --url http://example.invalid/v1 --model m "x" 2>&1 </dev/null) && { echo "ascode test: a key over http must be refused"; exit 1; }
echo "$out" | grep -q "only sent over https" || { echo "ascode test: the refusal: $out"; exit 1; }
HOME="$T/h4" "$A" config > out7.txt 2>&1; grep -q "provider custom" out7.txt && ! grep -q "oa-secret" out7.txt || { echo "ascode test: config: $(cat out7.txt)"; exit 1; }
# the line at the prompt: arrows move in it, Up brings back an earlier one, Ctrl-C twice leaves; /reset; an account low on credit
: > req.log
A="$A" python3 - <<'PY' || { echo "ascode test: the line editor"; exit 1; }
import os, pty, select, time, json, fcntl, termios, struct
home = os.path.abspath('h4')
pid, fd = pty.fork()
if pid == 0:
    os.execve(os.environ['A'], ['ascode'], dict(os.environ, HOME=home))
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', 30, 40, 0, 0))
out = b''
def want(text, t=10):
    global out
    end = time.time() + t
    while text.encode() not in out:
        r, _, _ = select.select([fd], [], [], max(0, end - time.time()))
        if not r: raise SystemExit('no %r in %r' % (text, out[-500:]))
        try: out += os.read(fd, 4096)
        except OSError: raise SystemExit('ascode ended while waiting for %r: %r' % (text, out[-500:]))
    seen = out.split(text.encode(), 1)[0]; out = out.split(text.encode(), 1)[1]; return seen
def keys(k): time.sleep(0.15); os.write(fd, k if isinstance(k, bytes) else k.encode())
def sent():
    r = [json.loads(l) for l in open('req.log')]
    p = [x for x in r if x['path'].endswith('/chat/completions')]
    return [m['content'] for m in p[-1]['body']['messages'] if m['role'] == 'user'][-1], p[-1]['body']
want('\n\r> \x1b[J')
keys('plin'); keys(b'\x1b[D\x1b[D'); keys('a'); keys('\r'); want('plain done'); want('\n\r> \x1b[J'); assert sent()[0] == 'plain', sent()[0]
keys('xlain'); keys(b'\x1b[H'); keys(b'\x1b[3~'); keys('p'); keys(b'\x1b[F'); keys('x'); keys(b'\x7f'); keys('\r'); want('plain done'); want('\n\r> \x1b[J'); assert sent()[0] == 'plain', sent()[0]
keys(b'\x1b[A'); keys(' again\r'); want('done'); want('\n\r> \x1b[J'); assert sent()[0] == 'plain again', sent()[0]
keys('\u0e01\u0e49\u0e02'); keys(b'\x1b[D'); keys('\u0e04'); keys(b'\x1b[H'); keys(b'\x1b[C\x1b[C'); keys('!'); keys('\r'); want('done'); want('\n\r> \x1b[J')
assert sent()[0] == '\u0e01\u0e49!\u0e04\u0e02', ascii(sent()[0])
shown = out
keys('half a line'); keys(b'\x03'); want('again to leave'); want('\n\r> \x1b[J'); keys('plain\r'); want('plain done'); want('\n\r> \x1b[J'); assert sent()[0] == 'plain', 'Ctrl-C once clears the line'
keys('/modek\r'); w = want('\n\r> \x1b[J'); assert b'/model' in w, w
keys('/max 0\r'); want('\n\r> \x1b[J'); keys('/model vendor/poor\r'); want('\n\r> \x1b[J'); keys('hi\r'); w = want('plain done'); assert b'7537' in w, w; want('\n\r> \x1b[J')
assert sent()[1]['max_tokens'] <= 7537, sent()[1].get('max_tokens')
keys('/reset\r'); want('[y/n]'); keys('n\r'); want('\n\r> \x1b[J'); assert os.path.exists(home + '/.config/ascode/config')
keys('/reset\r'); want('[y/n]'); keys('y\r'); want('\n\r> \x1b[J'); assert not os.path.exists(home + '/.config/ascode/config') and os.path.exists(home + '/.config/ascode/key.custom')
keys(b'\x03'); want('again to leave'); keys(b'\x03')
assert os.waitpid(pid, 0)[1] == 0
PY
HOME="$T/h4" "$A" reset --all </dev/null > out8.txt 2>&1 && [ -e "$T/h4/.config/ascode/key.custom" ] && { echo "ascode test: reset without -y and nobody to ask must keep the files"; exit 1; }
HOME="$T/h4" "$A" reset --all -y </dev/null > out8.txt 2>&1 || { echo "ascode test: reset -y: $(cat out8.txt)"; exit 1; }
[ ! -e "$T/h4/.config/ascode/key.custom" ] || { echo "ascode test: reset --all keeps a key"; exit 1; }
# ---- 0.4.0: glob, read FROM TO (the scripted model)
mkdir -p hg hpn hpg hini hs hnone hl hl2 hu
mkdir -p gl/src/sub gl/.git; cd gl
printf 'l1\nl2\nl3\nl4\nl5\n' > r.txt; : > src/a.j; : > src/b.jex; : > src/sub/c.j; : > .git/x.j; : > top.j
t() { printf '%s\ndone\n' "$1" > one.txt; "$A" --model mock:one.txt --mode read go 2>&1 </dev/null; }
o=$(t 'tool glob *.j'); echo "$o" | grep -q '^src/a.j$' && echo "$o" | grep -q '^src/sub/c.j$' && echo "$o" | grep -q '^top.j$' && ! echo "$o" | grep -q 'x.j' && ! echo "$o" | grep -q 'b.jex' || { echo "ascode test: glob *.j: $o"; exit 1; }
o=$(t 'tool glob src/*.j'); echo "$o" | grep -q '^src/a.j$' && ! echo "$o" | grep -q 'c.j' || { echo "ascode test: glob src/*.j: $o"; exit 1; }
o=$(t 'tool glob **/c.?'); echo "$o" | grep -q '^src/sub/c.j$' || { echo "ascode test: glob **/c.?: $o"; exit 1; }
o=$(t 'tool glob nothing*'); echo "$o" | grep -q '^no match$' || { echo "ascode test: glob no match: $o"; exit 1; }
o=$(t 'tool read r.txt | 2 | 3'); echo "$o" | grep -q '^l2$' && echo "$o" | grep -q '^l3$' && ! echo "$o" | grep -q '^l1$' && ! echo "$o" | grep -q '^l4$' || { echo "ascode test: read 2 3: $o"; exit 1; }
o=$(t 'tool read r.txt | 4'); echo "$o" | grep -q '^l5$' && ! echo "$o" | grep -q '^l3$' || { echo "ascode test: read 4: $o"; exit 1; }
o=$(t 'tool read r.txt | 9 | 12'); echo "$o" | grep -q 'has 5 lines' || { echo "ascode test: read past the end: $o"; exit 1; }
o=$(t 'tool read r.txt'); echo "$o" | grep -q '^l1$' && echo "$o" | grep -q '^l5$' || { echo "ascode test: read whole: $o"; exit 1; }
cd ..
U="http://127.0.0.1:$(cat port)/v1"
oa() { "$A" --provider custom --url "$U" --model vendor/small-model "$@"; }
last_req() { python3 -c "
import json
r=[json.loads(l) for l in open('req.log')]
p=[x for x in r if x['path'].endswith('/chat/completions')]
print(json.dumps(p[-1]['body']))"; }

# ---- 0.4.0: glob over 200 files, read with numbers from the model (chat completions)
mkdir mg; for i in $(seq 1 230); do : > mg/f$i.txt; done; printf 'a\nb\nc\nd\n' > mg/r.txt
: > req.log
( cd mg; printf 'tool:glob:{"pattern":"f*.txt"}\n' | HOME="$T/hg" oa --mode read > ../outg.txt 2>&1 ) || { echo "ascode test: glob chat: $(cat outg.txt)"; exit 1; }
python3 - <<'PY' || { echo "ascode test: glob 200 / read range"; exit 1; }
import json
r=[json.loads(l) for l in open('req.log')]
p=[x for x in r if x['path'].endswith('/chat/completions')]
tool=[m for m in p[-1]['body']['messages'] if m['role']=='tool'][-1]['content']
ls=tool.strip().split('\n')
assert len([l for l in ls if l.startswith('f')])==200 and 'cut at 200' in ls[-1], tool[-80:]
PY
: > req.log
( cd mg; printf 'tool:read:{"path":"r.txt","from":2,"to":3}\n' | HOME="$T/hg" oa --mode read > ../outg.txt 2>&1 )
python3 - <<'PY' || { echo "ascode test: read with numbers"; exit 1; }
import json
r=[json.loads(l) for l in open('req.log')]
p=[x for x in r if x['path'].endswith('/chat/completions')]
assert [m for m in p[-1]['body']['messages'] if m['role']=='tool'][-1]['content']=='b\nc\n', p[-1]['body']['messages'][-1]
PY

# ---- 0.4.0: the project note (ASCODE.md) and /init
mkdir pn pg; printf 'Use tabs always.\n' > pn/ASCODE.md
: > req.log; ( cd pn; HOME="$T/hpn" oa "plain" > ../outp.txt 2>&1 </dev/null )
last_req | grep -q 'Use tabs always' || { echo "ascode test: the note of the folder is not told"; exit 1; }
mkdir -p hpg/.config/ascode; printf 'Global rule seven.\n' > hpg/.config/ascode/ASCODE.md
: > req.log; ( cd pg; HOME="$T/hpg" oa "plain" > ../outp.txt 2>&1 </dev/null )
last_req | grep -q 'Global rule seven' || { echo "ascode test: the global note is not told"; exit 1; }
: > req.log; ( cd pn; HOME="$T/hpg" oa "plain" > ../outp.txt 2>&1 </dev/null )
last_req | grep -q 'Use tabs always' && ! last_req | grep -q 'Global rule seven' || { echo "ascode test: the folder note comes first"; exit 1; }
mkdir ini; ( cd ini; printf '/init\n' | HOME="$T/hini" oa > ../outi.txt 2>&1 ); [ -s ini/ASCODE.md ] || { echo "ascode test: /init wrote nothing: $(cat outi.txt)"; exit 1; }
echo "mine" > ini/ASCODE.md; ( cd ini; printf '/init\n' | HOME="$T/hini" oa > ../outi.txt 2>&1 )
[ "$(cat ini/ASCODE.md)" = mine ] && grep -q "already" outi.txt || { echo "ascode test: /init must not overwrite: $(cat outi.txt)"; exit 1; }

# ---- 0.4.0: a talk is kept and goes on
HS="$T/hs"
users() { python3 -c "
import json
r=[json.loads(l) for l in open('req.log')]
p=[x for x in r if x['path'].endswith('/chat/completions')]
print(len([m for m in p[-1]['body']['messages'] if m['role']=='user']))"; }
: > req.log; HOME="$HS" ASCODE_API_KEY=secret-zz-9 oa "plain" > outs.txt 2>&1 </dev/null
[ -s "$HS/.local/share/ascode/last.talk" ] || { echo "ascode test: no last.talk: $(cat outs.txt)"; exit 1; }
grep -q "secret-zz-9" "$HS/.local/share/ascode/last.talk" && { echo "ascode test: the key is in the talk"; exit 1; }
[ "$(users)" = 1 ] || { echo "ascode test: first talk"; exit 1; }
HOME="$HS" oa --continue "plain" > outs.txt 2>&1 </dev/null; [ "$(users)" = 2 ] || { echo "ascode test: --continue did not go on: $(cat outs.txt)"; exit 1; }
printf '/continue\nplain\n/save work\n/talks\n/exit\n' | HOME="$HS" oa > outs.txt 2>&1
[ "$(users)" = 3 ] || { echo "ascode test: /continue: $(cat outs.txt)"; exit 1; }
grep -q "kept as work" outs.txt && grep -q " work$" outs.txt && grep -q " last$" outs.txt || { echo "ascode test: /save /talks: $(cat outs.txt)"; exit 1; }
[ -s "$HS/.local/share/ascode/work.talk" ] || { echo "ascode test: no work.talk"; exit 1; }
HOME="$HS" oa --resume work "plain" > outs.txt 2>&1 </dev/null; [ "$(users)" = 4 ] || { echo "ascode test: --resume: $(cat outs.txt)"; exit 1; }
HOME="$HS" oa --resume nosuch "plain" > outs.txt 2>&1 </dev/null && { echo "ascode test: --resume nosuch must fail"; exit 1; }
grep -q "no talk named nosuch" outs.txt || { echo "ascode test: resume message: $(cat outs.txt)"; exit 1; }
HOME="$T/hnone" oa --continue "plain" > outs.txt 2>&1 </dev/null && { echo "ascode test: --continue with nothing must fail"; exit 1; }
# the talk of another kind of provider is refused
HOME="$HS" ANTHROPIC_API_KEY=k ASCODE_API_URL=http://127.0.0.1:1/x "$A" --continue "plain" > outs.txt 2>&1 </dev/null && { echo "ascode test: a talk of another kind"; exit 1; }
grep -q "another kind" outs.txt || { echo "ascode test: kind message: $(cat outs.txt)"; exit 1; }

# ---- 0.4.0: a long talk: the oldest tool results are cut, the last 6 messages never
printf '%02000d' 0 > mg/big.txt
: > req.log
( cd mg; printf '/limit 3000\ntool:read:{"path":"big.txt"}\ntool:read:{"path":"big.txt"}\ntool:read:{"path":"big.txt"}\ntool:read:{"path":"big.txt"}\ntool:read:{"path":"big.txt"}\n' | HOME="$T/hl" oa --mode read > ../outl.txt 2>&1 )
python3 - <<'PY' || { echo "ascode test: the long talk"; exit 1; }
import json
r=[json.loads(l) for l in open('req.log')]
p=[x for x in r if x['path'].endswith('/chat/completions')]
m=p[-1]['body']['messages'][1:]
assert len(m)==19, len(m)
tools=[i for i,x in enumerate(m) if x['role']=='tool']
assert tools==[2,6,10,14,18], tools
for i in (2,6,10):
    assert m[i]['content'].startswith('(old result cut') and m[i]['tool_call_id']=='call_t', m[i]
for i in (14,18): assert len(m[i]['content'])>=2000, (i, len(m[i]['content']))
PY
# the default limit is 60000 and a small talk is not touched
: > req.log; ( cd mg; printf 'tool:read:{"path":"big.txt"}\nplain\n' | HOME="$T/hl2" oa --mode read > ../outl.txt 2>&1 )
last_req | grep -q 'old result cut' && { echo "ascode test: a small talk was cut"; exit 1; }
printf '/limit\n/limit 5000\n/config\n' | HOME="$T/hl2" oa > outl.txt 2>&1; grep -q "limit 60000" outl.txt && grep -q "limit    5000" outl.txt || { echo "ascode test: /limit: $(cat outl.txt)"; exit 1; }

# ---- 0.4.0: /undo
mkdir ud; printf 'one' > ud/u.txt
( cd ud; printf 'tool:edit:{"path":"u.txt","old":"one","new":"two"}\ntool:edit:{"path":"u.txt","old":"two","new":"three"}\ntool:write:{"path":"n.txt","content":"x"}\n/undo\n/undo\n/undo\n/undo\n' | HOME="$T/hu" oa --mode auto > ../outu.txt 2>&1 )
[ "$(cat ud/u.txt)" = one ] && [ ! -e ud/n.txt ] || { echo "ascode test: /undo: $(cat ud/u.txt) $(ls ud): $(cat outu.txt)"; exit 1; }
grep -q "removed n.txt" outu.txt && grep -q "restored u.txt" outu.txt && grep -q "nothing to undo" outu.txt || { echo "ascode test: /undo messages: $(cat outu.txt)"; exit 1; }
# a refused change leaves nothing to undo
( cd ud; printf 'tool:edit:{"path":"u.txt","old":"one","new":"zero"}\n/undo\n' | HOME="$T/hu" oa --mode read > ../outu.txt 2>&1 ); grep -q "nothing to undo" outu.txt && [ "$(cat ud/u.txt)" = one ] || { echo "ascode test: undo after refusal: $(cat outu.txt)"; exit 1; }
# the list of commands under the prompt: "/" shows them, "/mo" filters, Tab completes (needs jpty, built next door)
if [ -x ../jpty/_out/jpty ]; then
  H2=$(mktemp -d)
  OUT=$( ( sleep 1.5; printf '/mo'; sleep 0.4; printf '\033[B'; sleep 0.3; printf '\t'; sleep 0.4; printf '\025'; sleep 0.2; printf '/exit\r'; sleep 0.5 ) | HOME=$H2 timeout 30 ../jpty/_out/jpty -w 40 -h 20 ./_out/ascode --provider local --model local:x 2>&1 | sed 's/\x1b\[[0-9;?]*[A-Za-z]/ /g' | tr -d '\r' || true)
  echo "$OUT" | grep -q "/mode  ask, read or auto" || { echo "ascode test: the list of commands is not shown"; exit 1; }
  echo "$OUT" | grep -q "> /model " || { echo "ascode test: Tab did not complete the chosen command"; exit 1; }
  rm -rf "$H2"
fi
# Claude Code was taken out of ascode: the old words say where to go, and an old setting does not silently become another provider
CCH=$(mktemp -d)
for words in "--provider claudecode x" "--model claudecode:opus x" "claudecode" "login"; do
    out=$(HOME="$CCH" "$A" $words 2>&1 </dev/null) && { echo "ascode test: '$words' must not succeed: $out"; exit 1; }
    case "$out" in *"run  claude  itself"*) ;; *) echo "ascode test: '$words': $out"; exit 1 ;; esac
done
mkdir -p "$CCH/.config/ascode"; printf 'provider = claudecode\n' > "$CCH/.config/ascode/config"
out=$(HOME="$CCH" "$A" "hello" 2>&1 </dev/null || true)
case "$out" in *"run  claude  itself"*"ascode setup"*) ;; *) echo "ascode test: an old claudecode setting: $out"; exit 1 ;; esac
rm -rf "$CCH"
# the line editor on a real screen: moving the cursor must not take letters away
python3 "${A%/_out/ascode}/linetest.py" "$A" ">" --provider ollama --model x || { echo "ascode test: the screen of the line editor"; exit 1; }
# docs/CLI-STANDARD.md: a wrong flag is marked with the word that was meant (exit 2); help on the standard output (exit 0)
rc=0; got=$("$A" --mdoe read </dev/null 2>&1) || rc=$?
[ "$rc" = 2 ] || { echo "ascode test: a wrong flag must exit 2 (got $rc)"; exit 1; }
case "$got" in *'unknown flag "--mdoe"'*'^^^^^^'*'did you mean:  ascode --mode'*) ;; *) echo "ascode test: the message of a wrong flag: $got"; exit 1 ;; esac
"$A" help </dev/null | grep -q "a harness for a model" || { echo "ascode test: ascode help"; exit 1; }
echo "ascode test: ok"
