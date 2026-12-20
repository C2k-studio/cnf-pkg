# a pretend Supabase for the tests of authj sync: Auth (password login -> an access token) and the table authj_vault with the rule "a row belongs to the user who made it"
import base64, http.server, json, re, sys
USERS = {'me@example.org': ('good-pass', 'uuid-me'), 'other@example.org': ('other-pass', 'uuid-other'), 'noaccess@example.org': ('no-pass-1', 'uuid-noaccess')}
ANON = 'anon-key-123'
TOKENS = {}
ROWS = {}                         # user_id -> data
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def log_message(self, *a): pass
    def send(self, code, obj=None):
        body = json.dumps(obj).encode() if obj is not None else b''
        self.send_response(code); self.send_header('Content-Type', 'application/json'); self.send_header('Content-Length', str(len(body))); self.end_headers(); self.wfile.write(body)
    def user(self):
        a0 = self.headers.get('Authorization', '')
        if a0 == 'Bearer tok-uuid-noaccess': self.send(403, {'code': '42501', 'message': 'permission denied for table authj_vault'}); return None
        if self.headers.get('apikey') != ANON: self.send(401, {'message': 'Invalid API key'}); return None
        a = self.headers.get('Authorization', '')
        u = TOKENS.get(a[7:]) if a.startswith('Bearer ') else None
        if not u: self.send(401, {'message': 'JWT expired or missing'}); return None
        return u
    def do_POST(self):
        n = int(self.headers.get('Content-Length', '0')); d = json.loads(self.rfile.read(n) or b'{}')
        if self.path.startswith('/auth/v1/token'):
            if self.headers.get('apikey') != ANON: return self.send(401, {'message': 'Invalid API key'})
            u = USERS.get(d.get('email'))
            if not u or u[0] != d.get('password'): return self.send(400, {'error': 'invalid_grant', 'error_description': 'Invalid login credentials'})
            t = 'tok-' + u[1]; TOKENS[t] = u[1]
            return self.send(200, {'access_token': t, 'token_type': 'bearer', 'refresh_token': 'r'})
        if self.path.startswith('/auth/v1/signup'):
            if self.headers.get('apikey') != ANON: return self.send(401, {'message': 'Invalid API key'})
            if d.get('email') in USERS: return self.send(422, {'msg': 'User already registered'})
            USERS[d['email']] = (d['password'], 'uuid-' + d['email'])
            return self.send(200, {'id': 'uuid-' + d['email']})
        if self.path.startswith('/rest/v1/authj_vault'):
            u = self.user()
            if not u: return
            ROWS[u] = d['data']                                # upsert: the user_id is auth.uid(), never what the client says
            open(sys.argv[1] + '/stored', 'w').write(base64.b64decode(d['data']).decode('latin-1'))
            return self.send(201)
        self.send(404, {'message': 'not found'})
    def do_GET(self):
        if self.path.startswith('/auth/v1/settings'): return self.send(200, {'external': {}})
        if self.path.startswith('/rest/v1/authj_vault'):
            u = self.user()
            if not u: return
            return self.send(200, [{'data': ROWS[u]}] if u in ROWS else [])
        self.send(404, {'message': 'not found'})
s = http.server.ThreadingHTTPServer(('127.0.0.1', 0), H)
print(s.server_address[1], flush=True)
s.serve_forever()
