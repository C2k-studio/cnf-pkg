# a pretend GitHub for the tests of authj sync: two repositories (one private, one public), the files of the contents API with their sha
import base64, hashlib, http.server, json, re, sys
FILES = {}
TOKEN = 'tok-good'
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def log_message(self, *a): pass
    def send(self, code, obj):
        body = json.dumps(obj).encode()
        self.send_response(code); self.send_header('Content-Type', 'application/json'); self.send_header('Content-Length', str(len(body))); self.send_header('Connection', 'close'); self.end_headers(); self.wfile.write(body)
    def authed(self):
        if self.headers.get('Authorization') != 'Bearer ' + TOKEN:
            self.send(401, {'message': 'Bad credentials'}); return False
        return True
    def do_GET(self):
        if not self.authed(): return
        m = re.match(r'^/repos/([^/]+)/([^/]+)$', self.path)
        if m: return self.send(200 if m.group(2) in ('private-repo', 'public-repo') else 404, {'private': m.group(2) == 'private-repo'})
        m = re.match(r'^/repos/([^/]+)/([^/]+)/contents/(.+)$', self.path)
        if m:
            k = m.group(2) + '/' + m.group(3)
            if k not in FILES: return self.send(404, {'message': 'Not Found'})
            c, sha = FILES[k]
            return self.send(200, {'sha': sha, 'encoding': 'base64', 'content': '\n'.join(c[i:i + 60] for i in range(0, len(c), 60))})
        self.send(404, {'message': 'Not Found'})
    def do_PUT(self):
        if not self.authed(): return
        n = int(self.headers.get('Content-Length', '0')); d = json.loads(self.rfile.read(n))
        m = re.match(r'^/repos/([^/]+)/([^/]+)/contents/(.+)$', self.path)
        if not m or m.group(2) != 'private-repo': return self.send(404, {'message': 'Not Found'})
        k = m.group(2) + '/' + m.group(3)
        if k in FILES and d.get('sha') != FILES[k][1]: return self.send(409, {'message': 'sha does not match'})
        c = d['content'].replace('\n', '')
        FILES[k] = (c, hashlib.sha1(c.encode()).hexdigest())
        self.send(200 if 'sha' in d else 201, {'content': {'sha': FILES[k][1]}})
        open(sys.argv[1] + '/stored', 'w').write(base64.b64decode(c).decode('latin-1'))     # what the server holds, for the test to look at
s = http.server.ThreadingHTTPServer(('127.0.0.1', 0), H)
print(s.server_address[1], flush=True)
s.serve_forever()
