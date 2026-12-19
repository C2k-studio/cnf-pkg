# test_power.py AIRC: `airc wifi on` and `airc bt off` ask the app (a pretend app, test_fakeapp.py) for wifiset / btset with the word on / off
import os, subprocess, sys, tempfile, time
airc = sys.argv[1]
here = os.path.dirname(os.path.abspath(__file__))
d = tempfile.mkdtemp()
sock = os.path.join(d, "app.sock"); log = os.path.join(d, "requests.log")
srv = subprocess.Popen([sys.executable, os.path.join(here, "test_fakeapp.py")], env=dict(os.environ, FAKE_SOCK=sock, FAKE_LOG=log))
time.sleep(1)
bad = 0
def expect(name, ok):
    global bad
    if not ok: print("FAIL", name); bad += 1
env = dict(os.environ, CMF_API=sock)
r1 = subprocess.run([airc, "wifi", "on"], env=env, capture_output=True, text=True, timeout=10)
r2 = subprocess.run([airc, "bt", "off"], env=env, capture_output=True, text=True, timeout=10)
r3 = subprocess.run([airc, "wifi", "maybe"], env=env, capture_output=True, text=True, timeout=10)
srv.kill()
req = open(log).read() if os.path.exists(log) else ""
expect("airc wifi on asks the app for wifiset on", "b'wifiset', b'on'" in req and r1.returncode == 0)
expect("airc bt off asks the app for btset off", "b'btset', b'off'" in req and r2.returncode == 0)
expect("a word that is not on or off is refused (exit 2)", r3.returncode == 2)
print("airc power test:", "ok" if not bad else "FAIL")
sys.exit(1 if bad else 0)
