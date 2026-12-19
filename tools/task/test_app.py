# task power|thermal|uptime|disk against a fake app (the answer of the verb "sysinfo"): the numbers and the words come out right; without the app a clear message and exit 1
import os, socket, subprocess, sys, tempfile, threading, json
T = os.path.join(os.path.dirname(os.path.abspath(__file__)), "_out", "task")
INFO = "battery_pct 73\nplugged usb\nbattery_temp_c10 312\nvoltage_mv 4012\nhealth 2\nthermal_status 1\npower_save 0\nuptime_ms 93784000\nawake_ms 7200000\ndisk /data 128849018880 30064771072\ndisk /storage/emulated/0 128849018880 30064771072"
sock = os.path.join(tempfile.mkdtemp(), "api.sock")
srv = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM); srv.bind(sock); srv.listen(8); srv.settimeout(20)
def serve():
    while True:
        try: c, _ = srv.accept()
        except Exception: return
        d = b""
        while True:
            x = c.recv(4096)
            if not x: break
            d += x
        c.sendall(("0" + INFO).encode() if d.split(b"\0")[0] == b"sysinfo" else b"0ok")
        c.close()
threading.Thread(target=serve, daemon=True).start()
def run(*a, app=True):
    env = dict(os.environ)
    env.pop("CMF_API", None)
    if app: env["CMF_API"] = sock
    p = subprocess.run([T, *a], capture_output=True, text=True, env=env, stdin=subprocess.DEVNULL, timeout=20)
    return p.returncode, p.stdout, p.stderr
def check(c, m):
    if not c: print("task app test FAILED:", m); sys.exit(1)
rc, o, e = run("power"); check(rc == 0 and "73%" in o and "charging (usb)" in o and "31.2 C" in o and "good" in o, "power: " + o + e)
rc, o, e = run("power", "--json"); d = json.loads(o); check(d["percent"] == 73 and d["plugged"] == "usb", "power json")
rc, o, e = run("thermal"); check(rc == 0 and "31.2 C" in o and "light" in o, "thermal: " + o)
rc, o, e = run("uptime"); check(rc == 0 and "1 d 2 h 3 min" in o and "2 h 0 min" in o, "uptime: " + o)
rc, o, e = run("disk"); check(rc == 0 and "/data" in o and "% )" not in o and "(76%)" in o and "28.0 GB free" in o, "disk: " + o)
rc, o, e = run("disk", "--json"); d = json.loads(o); check(len(d) == 2 and d[0]["path"] == "/data", "disk json")
rc, o, e = run("power", app=False); check(rc == 1 and "needs the app cmf" in e, "no app: " + e)
print("task app test: ok")
