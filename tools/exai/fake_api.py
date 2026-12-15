# a pretend app for the tests of exai in cmf: listens on a unix socket like the app (library exapi) and answers "npu ..."
# usage: fake_api.py SOCKET LOG MODE     MODE: face | old | broken
import os, socket, sys
path, log, mode = sys.argv[1], sys.argv[2], sys.argv[3]
if os.path.exists(path): os.remove(path)
s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM); s.bind(path); s.listen(8); s.settimeout(40)
print('ready', flush=True)
while True:
    try: c, _ = s.accept()
    except socket.timeout: break
    data = b''
    while True:
        d = c.recv(4096)
        if not d: break
        data += d
    words = data.decode().split('\0')
    open(log, 'a').write(' | '.join(words) + '\n')
    if mode == 'old': c.sendall(b'1there is no such word')
    elif mode == 'broken': c.sendall(b'1the NPU did not answer in 20 seconds')
    elif words[:2] == ['npu', 'info']: c.sendall(b'0NPU: yes')
    elif words[:2] == ['npu', 'faces']: c.sendall(b'0image 256 256\nface 90 36 45 53 94 101 55 123 54\n')
    else: c.sendall(b'1unknown')
    c.close()
