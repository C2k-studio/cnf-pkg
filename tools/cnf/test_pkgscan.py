# test_pkgscan.py CNF: `cnf scanup` and `cnf search` look at the PACKAGES of cnf-pkg (programs such as clang, rust, python) as well as the tools (a local fixture)
import functools, http.server, json, os, subprocess, sys, tempfile, threading
cnf = sys.argv[1]
T = tempfile.mkdtemp()
raw = os.path.join(T, "raw"); os.makedirs(raw); os.makedirs(os.path.join(T, "bin"))
open(os.path.join(raw, "tools.txt"), "w").write("tooly|a test tool|basics\n")
open(os.path.join(raw, "versions.txt"), "w").write("tooly 1.0.0\n")
index = os.path.join(T, "index.json")
json.dump([
  {"name": "rustlike", "version": "2.5.0", "arch": "aarch64", "url": "file:///x", "sha256": "0", "size": 5000000, "unpacked": 9000000, "depends": [], "bin": ["bin/rustlike"]},
  {"name": "libonly", "version": "1.0", "arch": "aarch64", "url": "file:///y", "sha256": "0", "size": 1000, "unpacked": 2000, "depends": [], "bin": []},
], open(index, "w"))
class Q(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Q, directory=raw))     # scanup puts ?x=time after the address: a file:// address cannot take it
threading.Thread(target=srv.serve_forever, daemon=True).start()
env = dict(os.environ, HOME=T, PREFIX=T, JCMPTOOLS_RAW="http://127.0.0.1:%d" % srv.server_address[1], JC_PKG_INDEX=index, JC_PKG_ROOT=T, TERM="dumb")
env.pop("CMF_API", None)
bad = 0
def expect(name, ok):
    global bad
    if not ok: print("FAIL", name); bad += 1
r = subprocess.run([cnf, "scanup"], env=env, capture_output=True, text=True, timeout=60, stdin=subprocess.DEVNULL)
expect("scanup lists the package with its version and size", "new  rustlike 2.5.0" in r.stdout and "package, download 4.8 MB" in r.stdout)
expect("scanup does not list a library that brings no program", "libonly" not in r.stdout)
expect("scanup counts tools and packages", "2 tools and packages" in r.stdout)
r2 = subprocess.run([cnf, "search", "rustlike"], env=env, capture_output=True, text=True, timeout=60, stdin=subprocess.DEVNULL)
expect("search finds the package", "rustlike" in r2.stdout and "2.5.0" in r2.stdout)
print("cnf package scan test:", "ok" if not bad else "FAIL")
if bad: print(r.stdout[-500:], r.stderr[-300:])
sys.exit(1 if bad else 0)
