import socket, os, time
path = os.environ["FAKE_SOCK"]
try: os.unlink(path)
except OSError: pass
srv = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM); srv.bind(path); srv.listen(5); srv.settimeout(30)
t0 = time.time()
while time.time() - t0 < 30:
    try: c, _ = srv.accept()
    except socket.timeout: break
    d = b""
    while True:
        x = c.recv(4096)
        if not x: break
        d += x
    if d.split(b"\0")[0] == b"heading": c.sendall(b"047")
    else: c.sendall(b"0ok")
    c.close()
