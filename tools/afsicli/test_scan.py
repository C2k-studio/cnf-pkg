# afsicli test: fixtures written here from the file-format specs (FLAC metadata blocks, ID3v2.3/2.4, RIFF WAVE); the expected library lines are the values put in.
import os, struct, subprocess, sys, tempfile, wave
exe = os.path.abspath(sys.argv[1])
T = tempfile.mkdtemp(); M = os.path.join(T, 'music'); os.makedirs(os.path.join(M, 'Album Two')); H = os.path.join(T, 'home'); os.makedirs(H)

def flac(path, title, artist, album, rate, total):
    si = struct.pack('>HHBBB', 4096, 4096, 0, 0, 0) + b'\0' * 0
    si = struct.pack('>HH', 4096, 4096) + b'\0\0\0' + b'\0\0\0'
    packed = (rate << 44) | (1 << 41) | (15 << 36) | total   # rate 20 bits, channels-1 3 bits, bps-1 5 bits, total 36 bits
    si += packed.to_bytes(8, 'big') + b'\0' * 16
    vend = b'test'
    cm = [b'TITLE=' + title.encode(), b'ARTIST=' + artist.encode(), b'album=' + album.encode()]
    vc = struct.pack('<I', len(vend)) + vend + struct.pack('<I', len(cm)) + b''.join(struct.pack('<I', len(c)) + c for c in cm)
    blk = lambda last, t, d: bytes([(128 if last else 0) | t]) + len(d).to_bytes(3, 'big') + d
    open(path, 'wb').write(b'fLaC' + blk(0, 0, si) + blk(1, 4, vc) + b'\xff\xf8' * 10)

def syn(n): return bytes([(n >> 21) & 127, (n >> 14) & 127, (n >> 7) & 127, n & 127])
def id3(path, ver, frames):
    body = b''
    for fid, enc, text in frames:
        d = bytes([enc]) + text
        body += fid.encode() + (len(d).to_bytes(4, 'big') if ver == 3 else syn(len(d))) + b'\0\0' + d
    open(path, 'wb').write(b'ID3' + bytes([ver, 0, 0]) + syn(len(body)) + body + b'\xff\xfb' * 50)

flac(os.path.join(M, 'one.flac'), 'Blue Song', 'The Band', 'First', 44100, 44100 * 125)
id3(os.path.join(M, 'Album Two', 'two.mp3'), 3, [('TIT2', 1, b'\xff\xfe' + 'สวัสดี'.encode('utf-16-le')), ('TPE1', 0, 'Caf\xe9'.encode('latin-1')), ('TALB', 1, b'\xff\xfe' + 'Two'.encode('utf-16-le'))])
id3(os.path.join(M, 'Album Two', 'three.mp3'), 4, [('TIT2', 3, 'Tab\there'.encode()), ('TPE1', 3, b'Zed')])
w = wave.open(os.path.join(M, 'four.wav'), 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(8000); w.writeframes(b'\0\0' * 8000 * 3); w.close()
open(os.path.join(M, 'clip.mp4'), 'wb').write(b'x' * 64); open(os.path.join(M, 'bad\tname.mp3'), 'wb').write(b'x'); open(os.path.join(M, 'notes.txt'), 'w').write('x'); open(os.path.join(M, '.hidden.flac'), 'w').write('x')
env = dict(os.environ, AFSIC_HOME=os.path.join(H, 'lib'))
def run(*a, inp=None):
    return subprocess.run([exe, *a], env=env, capture_output=True, text=True, input=inp)
r = run('scan', M)
assert r.returncode == 0 and r.stdout.startswith('5 songs in 2 folders') and '1 file(s) with a tab' in r.stderr, r
rows = {os.path.basename(l.split('\t')[0]): l.split('\t') for l in open(os.path.join(H, 'lib', 'library.tsv')).read().splitlines()}
assert rows['one.flac'][1:6] == ['Blue Song', 'The Band', 'First', '125', 'flac'], rows['one.flac']
assert rows['two.mp3'][1:4] == ['สวัสดี', 'Café', 'Two'], rows['two.mp3']
assert rows['three.mp3'][1:4] == ['Tab here', 'Zed', 'Album Two'], rows['three.mp3']
assert rows['four.wav'][1:6] == ['four', '', 'music', '3', 'wav'], rows['four.wav']
assert len(rows) == 5 and rows['clip.mp4'][5] == 'mp4'
r = run('list', 'band'); assert r.returncode == 0 and 'Blue Song' in r.stdout and '2:05' in r.stdout and 'Zed' not in r.stdout, r
r = run('list', 'zed', 'tab'); assert 'Tab here' in r.stdout and r.stdout.count('\n') == 1, r
assert run('list', 'nothing-like-this').returncode == 1
assert run('mode', 'nope').returncode == 2 and run('--nope').returncode == 2
assert run('mode', 'popup').returncode == 0 and run('mode').stdout.strip() == 'mode: popup'
# play goes to a pretend mujic: terminal mode runs it, popup mode adds -b and asks the app for the window
B = os.path.join(T, 'bin'); os.makedirs(B); log = os.path.join(T, 'log')
open(os.path.join(B, 'mujic'), 'w').write('#!/bin/sh\necho "$MUJIC_DIR|$*" > %s\n' % log); os.chmod(os.path.join(B, 'mujic'), 0o755)
env['PATH'] = B + ':' + env['PATH']
r = run('play', 'blue'); assert open(log).read().strip() == M + '|play one.flac -b' and '\x1b]7777;music;window\x07' in r.stdout, (open(log).read(), r.stdout)
run('mode', 'terminal'); run('play', 'zed'); assert open(log).read().strip() == M + '/Album Two|play three.mp3'
open(os.path.join(B, 'afengine'), 'w').write('#!/bin/sh\necho "afengine $*" > %s\n' % log); os.chmod(os.path.join(B, 'afengine'), 0o755)
run('play', 'clip'); assert open(log).read().strip() == 'afengine play ' + M + '/clip.mp4', open(log).read()
# the menu: a search, the mode key (inline -> popup), a number, quit
run('mode', 'inline')
r = run(inp='/blue\nm\n1\nq\n'); assert r.returncode == 0 and open(log).read().strip() == M + '|play one.flac -b' and 'mode: popup' in r.stdout, (r.stdout, open(log).read())
assert run('mode').stdout.strip() == 'mode: popup'
run('mode', 'terminal'); r = run(inp='m\nq\n'); assert 'mode: terminal' in r.stdout and run('mode').stdout.strip() == 'mode: inline', (r.stdout, run('mode').stdout)
print('afsicli test: ok')
