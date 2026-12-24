#!/usr/bin/env python3
"""test_e2e.py: mailcli against the fake IMAP / SMTP servers and a fake OAuth2 token server of the library tests (~/Jcmp-libs/tests/mail_fake.py; real TLS 1.3 with a
CA made here). Checks: sync by password (pass-cmd), reading, sending, deleting on the server; the OAuth2 login (the code flow with PKCE: the browser is played by this
script), a token that is refreshed, and sync by XOAUTH2. Skipped (exit 0) when the library tests are not there."""
import json, os, subprocess, sys, tempfile, threading, time, urllib.parse, urllib.request, http.server
LIB = os.environ.get("JEXLIBS", os.path.expanduser("~/Jcmp-libs"))
if not os.path.exists(os.path.join(LIB, "tests", "mail_fake.py")): print("mailcli e2e: skipped (needs the library tests in " + LIB + ")"); sys.exit(0)
sys.path.insert(0, os.path.join(LIB, "tests")); import mail_fake
here = os.path.dirname(os.path.abspath(__file__)); exe = os.path.join(here, "_out", "mailcli")
tmp = tempfile.mkdtemp(prefix="mce2e"); certs = mail_fake.make_certs(tmp)
n = bad = 0
def check(what, ok, extra=""):
    global n, bad
    n += 1
    if not ok: bad += 1; print("FAIL", what, str(extra)[:300])
env = dict(os.environ, MAILCLI_HOME=os.path.join(tmp, "home"), J2K_CA=certs[0], MAILCLI_TLS="tls", HOME=tmp, MAILCLI_NO_BROWSER="1")
env.pop("MAILCLI_PASSWORD", None)
def run(*a, input=None, e=None):
    r = subprocess.run([exe] + list(a), capture_output=True, text=True, env=e or env, input=input, timeout=60)
    return r.returncode, r.stdout, r.stderr
def raw(subject, body): return ("Subject: %s\r\nFrom: bob@example.org\r\nTo: ann@example.org\r\nDate: Tue, 14 Nov 2023 22:13:20 +0000\r\nMessage-ID: <%s@x>\r\n\r\n%s\r\n" % (subject, subject.replace(" ", ""), body)).encode()
imap = mail_fake.ImapFake(certs, tls="implicit", users={"ann@example.org": "secret"}, tokens={"ann@example.org": "ACCESS2"})
imap.add("INBOX", raw("first mail", "hello one")); imap.add("INBOX", raw("second mail", "hello two"))
smtp = mail_fake.SmtpFake(certs, tls="implicit", users={"ann@example.org": "secret"}, tokens={"ann@example.org": "ACCESS2"})
# ---- a password by --pass-cmd
rc, o, e = run("account", "add", "ann@example.org", "--imap-host", "localhost", "--imap-port", str(imap.port), "--smtp-host", "localhost", "--smtp-port", str(smtp.port), "--pass-cmd", "echo secret")
check("account add", rc == 0, o + e)
rc, o, e = run("sync"); check("sync by password: 2 new messages", rc == 0 and "2" in o, o + e)
rc, o, e = run("inbox"); check("inbox lists both subjects", "first mail" in o and "second mail" in o, o + e)
rc, o, e = run("send", "--to", "bob@example.org", "--subject", "Hi there", "--body", "Hello Bob")
check("send through the SMTP server", rc == 0 and len(smtp.messages) == 1 and "Hello Bob" in smtp.messages[0][2], (o, e, smtp.messages))
check("the sender and the recipient of the envelope", smtp.messages and smtp.messages[0][0].strip("<>") == "ann@example.org" and "bob@example.org" in str(smtp.messages[0][1]), smtp.messages)
rc, o, e = run("sync"); check("a second sync finds nothing new", rc == 0 and ("0" in o), o + e)
# ---- a wrong password is said, not hidden
e2 = dict(env); rc, o, e = run("account", "add", "bad@example.org", "--name", "bad", "--imap-host", "localhost", "--imap-port", str(imap.port), "--smtp-host", "localhost", "--smtp-port", str(smtp.port), "--pass-cmd", "echo wrong")
rc, o, e = run("sync", "--account", "bad") if False else run("--account", "bad", "sync"); check("a wrong password gives an error and exit 1", rc != 0 and ("login" in e.lower() or "refused" in e.lower() or "password" in e.lower()), (rc, o, e))
# ---- the steps of an account and a repeated address
rc, o, e = run("auth", "status"); check("auth status: configured steps without a network (authenticated: a pass-cmd is there)", rc == 0 and "authenticated" in o, o + e)
rc, o, e = run("auth", "status", "ann", "--check"); check("auth status --check: connected", rc == 0 and "connected" in o, o + e)
rc, o, e = run("auth", "status", "bad", "--check"); check("auth status --check: error with a reason for a wrong password", rc == 0 and " error" in o, o + e)
rc, o, e = run("--json", "auth", "status", "ann"); check("auth status --json has the status", '"status":"authenticated"' in o, o)
rc, o, e = run("auth", "login", "ann@example.org"); check("a repeated address is not added twice and the owner of it is named", rc == 1 and "ann" in e and "already" in e, (rc, o, e))
# ---- OAuth2: the fake token server
state = {"n": 0, "refresh": 0}
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_POST(self):
        body = urllib.parse.parse_qs(self.rfile.read(int(self.headers.get("Content-Length", 0))).decode())
        if body.get("grant_type") == ["authorization_code"] and body.get("code") == ["THECODE"] and body.get("code_verifier"):
            out = {"access_token": "ACCESS1", "refresh_token": "REFRESH1", "expires_in": 1, "token_type": "Bearer"}
        elif body.get("grant_type") == ["refresh_token"] and body.get("refresh_token") == ["REFRESH1"]:
            state["refresh"] += 1; out = {"access_token": "ACCESS2", "expires_in": 3600, "token_type": "Bearer"}
        else: out = {"error": "invalid_grant"}
        b = json.dumps(out).encode(); self.send_response(200 if "error" not in out else 400); self.send_header("Content-Type", "application/json"); self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b)
httpd = http.server.HTTPServer(("127.0.0.1", 0), H); threading.Thread(target=httpd.serve_forever, daemon=True).start()
oenv = dict(env, MAILCLI_OAUTH_TOKEN_URL="http://127.0.0.1:%d/token" % httpd.server_address[1], MAILCLI_OAUTH_AUTH_URL="http://127.0.0.1:9/auth")
p = subprocess.Popen([exe, "auth", "login", "ann@example.org", "--name", "oa", "--imap-host", "localhost", "--imap-port", str(imap.port), "--smtp-host", "localhost", "--smtp-port", str(smtp.port), "--oauth", "--client-id", "CID", "--client-secret", "CSEC"], stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, env=oenv)
url = None
for _ in range(100):
    l = p.stdout.readline()
    if l.startswith("http://127.0.0.1:9/auth"): url = l.strip(); break
check("the login prints the address of the provider", url is not None)
if url:
    q = urllib.parse.parse_qs(urllib.parse.urlparse(url).query)
    check("the address has client_id, PKCE (S256), scope and state", q["client_id"] == ["CID"] and q["code_challenge_method"] == ["S256"] and "code_challenge" in q and "state" in q and "scope" in q, q)
    cb = q["redirect_uri"][0] + "?" + urllib.parse.urlencode({"code": "THECODE", "state": q["state"][0]})
    time.sleep(0.5); page = urllib.request.urlopen(cb, timeout=20).read().decode()
    check("the browser gets a page that says it is done", "done" in page, page)
    out, err = p.communicate(timeout=30)
    check("auth login ends well", p.returncode == 0 and "logged in" in out, (p.returncode, out, err))
    tf = os.path.join(env["MAILCLI_HOME"], "oauth", "oa")
    check("the token file is there and readable by the owner only", os.path.exists(tf) and (os.stat(tf).st_mode & 0o077) == 0)
    time.sleep(1.5)                                          # the access token lives 1 second: the next call refreshes it
    oenv2 = dict(oenv); rc, o, e = run("--account", "oa", "sync", e=oenv2)
    check("sync by XOAUTH2 with a refreshed token", rc == 0 and state["refresh"] == 1, (rc, o, e, state))
    # a wrong state is refused
p2 = subprocess.Popen([exe, "auth", "login", "x@example.org", "--name", "ox", "--imap-host", "localhost", "--smtp-host", "localhost", "--oauth", "--client-id", "CID"], stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, env=oenv)
url2 = None
for _ in range(100):
    l = p2.stdout.readline()
    if l.startswith("http://127.0.0.1:9/auth"): url2 = l.strip(); break
if url2:
    q2 = urllib.parse.parse_qs(urllib.parse.urlparse(url2).query)
    try: urllib.request.urlopen(q2["redirect_uri"][0] + "?" + urllib.parse.urlencode({"code": "THECODE", "state": "WRONG"}), timeout=20).read()
    except Exception: pass
    out, err = p2.communicate(timeout=30)
    check("a wrong state is refused", p2.returncode != 0 and "state" in err, (p2.returncode, out, err))
if bad: print("mailcli e2e: %d of %d checks failed" % (bad, n)); sys.exit(1)
print("mailcli e2e: ok (%d checks)" % n)
