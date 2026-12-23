# mailcli test: a fake server is a folder of .eml files written here; the expected values come from those files (their headers and bodies are written by hand below), not from the output of the program.
import json, os, subprocess, sys, tempfile
M = os.path.abspath(sys.argv[1]); T = tempfile.mkdtemp()
H = os.path.join(T, 'home'); F = os.path.join(T, 'fake')
env = dict(os.environ, MAILCLI_HOME=H, MAILCLI_FAKE=F)
bad = 0
def run(*a, stdin=None):
    return subprocess.run([M, *a], env=env, capture_output=True, text=True, input=stdin, timeout=30)
def check(name, cond, detail=''):
    global bad
    if not cond: bad += 1; print('FAIL', name, detail)
inbox = os.path.join(F, 'work', 'INBOX'); os.makedirs(inbox)
msgs = {
 '001': ('Mon, 01 Jan 2024 10:00:00 +0000', 'alice@example.org', 'Lunch?', 'Shall we meet at noon?\nBring the report.\n'),
 '002': ('Tue, 02 Jan 2024 11:30:00 +0000', 'bob@example.org', 'Invoice 42 "final"', 'The invoice is attached.\n'),
 '003': ('Wed, 03 Jan 2024 09:15:00 +0000', 'carol@example.org', 'Folded subject', 'Hello Carol here.\n'),
}
for i, (d, f, s, b) in msgs.items():
    subj = s if i != '003' else 'Folded\r\n subject'
    open(os.path.join(inbox, i + '.eml'), 'wb').write(('Date: %s\r\nFrom: %s\r\nTo: me@example.org\r\nSubject: %s\r\n\r\n%s' % (d, f, subj, b.replace('\n', '\r\n'))).encode())
# accounts
r = run('account', 'add', 'work', '--email', 'me@example.org', '--backend', 'fake')
check('add', r.returncode == 0, r.stderr)
r = run('account', 'add', 'work', '--email', 'x@example.org', '--backend', 'fake'); check('add twice is refused', r.returncode == 1)
r = run('account', 'add', 'bad name', '--email', 'x@example.org'); check('a bad name', r.returncode == 1)
r = run('account', 'add', 'p', '--email', 'not-an-address'); check('a bad address', r.returncode == 1)
r = run('account', 'add', 'p', '--email', 'a@b.org', '--password', 'secret'); check('a password option is refused', r.returncode == 2 and 'never kept' in r.stderr)
r = run('account', 'add', 'q', '--email', 'a@b.org', '--backend', 'imap'); check('imap needs hosts', r.returncode == 1)
mode = oct(os.stat(os.path.join(H, 'accounts.tsv')).st_mode & 0o777); check('accounts file is private', mode == '0o600', mode)
r = run('--json', 'account', 'list'); check('account list json', json.loads(r.stdout) == [{'name': 'work', 'email': 'me@example.org', 'backend': 'fake'}], r.stdout)
# sync, inbox, read
r = run('sync'); check('sync', r.returncode == 0 and '3 new message(s)' in r.stdout, r.stdout + r.stderr)
r = run('sync'); check('sync again finds nothing new', '0 new message(s)' in r.stdout, r.stdout)
r = run('--json', 'inbox'); rows = json.loads(r.stdout)
check('inbox newest first', [x['id'] for x in rows] == ['003', '002', '001'], r.stdout)
check('inbox fields', rows[1]['from'] == 'bob@example.org' and rows[1]['subject'] == 'Invoice 42 "final"' and rows[1]['unread'] is True, str(rows[1]))
check('folded subject is one line', rows[0]['subject'] == 'Folded subject', rows[0]['subject'])
r = run('--json', 'inbox', '-n', '1'); check('inbox -n 1', [x['id'] for x in json.loads(r.stdout)] == ['003'])
r = run('--json', 'read', '001'); m = json.loads(r.stdout)
check('read', m['from'] == 'alice@example.org' and m['subject'] == 'Lunch?' and m['body'].replace('\r', '') == 'Shall we meet at noon?\nBring the report.\n', str(m))
r = run('--json', 'inbox', '--unread'); check('read marks seen', [x['id'] for x in json.loads(r.stdout)] == ['003', '002'], r.stdout)
r = run('read', 'zzz'); check('read of a missing id', r.returncode == 1)
r = run('read', '../x'); check('read of a path-like id is refused', r.returncode == 1 and 'not a message id' in r.stderr)
r = run('inbox'); check('inbox text', r.stdout.splitlines()[0].startswith('* 003  carol@example.org  Folded subject'), r.stdout)
# search
r = run('--json', 'search', 'invoice'); check('search in the subject', [x['id'] for x in json.loads(r.stdout)] == ['002'], r.stdout)
r = run('--json', 'search', 'noon', 'report'); check('search in the body, all words', [x['id'] for x in json.loads(r.stdout)] == ['001'], r.stdout)
r = run('search', 'nothinglikethis'); check('search with no hit exits 1', r.returncode == 1)
# send
r = run('send', '--to', 'dave@example.org', '--subject', 'Hi there', '--body', 'line one\nline two\n'); check('send', r.returncode == 0, r.stderr)
import email, email.policy, email.utils, datetime
sent_raw = open(os.path.join(F, 'work', 'OUTBOX', '1.eml'), 'rb').read()
sm = email.message_from_bytes(sent_raw, policy=email.policy.default)
check('sent headers', sm['From'] == 'me@example.org' and sm['To'] == 'dave@example.org' and sm['Subject'] == 'Hi there' and sm['Message-ID'], sent_raw[:300])
d = email.utils.parsedate_to_datetime(sm['Date'])
check('sent date is valid and now', abs((datetime.datetime.now(datetime.timezone.utc) - d).total_seconds()) < 120, str(d))
check('sent body', sm.get_content().replace('\r\n', '\n').rstrip('\n') == 'line one\nline two', repr(sm.get_content()))
r = run('send', '--to', 'dave@example.org\r\nBcc: x@y.org', '--subject', 'x', '--body', 'b'); check('header injection in --to is refused', r.returncode == 1)
r = run('send', '--to', 'd@e.org', '--subject', 'a\nBcc: x@y.org', '--body', 'b'); check('header injection in subject is refused', r.returncode == 1)
r = run('send', '--to', 'd@e.org', '--subject', 'stdin', stdin='from stdin\n'); check('send from stdin', r.returncode == 0 and 'from stdin' in email.message_from_bytes(open(os.path.join(F, 'work', 'OUTBOX', '2.eml'), 'rb').read(), policy=email.policy.default).get_content())
r = run('send', '--to', 'd@e.org'); check('send needs a subject', r.returncode == 2)
# folders, move, delete, mark
r = run('--json', 'folders'); fo = {x['name']: x for x in json.loads(r.stdout)}
check('folders', fo['INBOX']['messages'] == 3 and fo['INBOX']['unread'] == 2 and fo['Sent']['messages'] == 2, r.stdout)
r = run('move', '002', 'Archive'); check('move', r.returncode == 0)
check('moved message leaves the inbox', [x['id'] for x in json.loads(run('--json', 'inbox').stdout)] == ['003', '001'])
check('inbox --folder', [x['id'] for x in json.loads(run('--json', 'inbox', '--folder', 'Archive').stdout)] == ['002'])
r = run('move', '002', 'bad folder'); check('a bad folder name is refused', r.returncode == 1)
r = run('mark', '002', '--read'); check('mark read', r.returncode == 0 and json.loads(run('--json', 'inbox', '--folder', 'Archive').stdout)[0]['unread'] is False)
r = run('mark', '002', '--unread'); check('mark unread', json.loads(run('--json', 'inbox', '--folder', 'Archive').stdout)[0]['unread'] is True)
r = run('mark', '002'); check('mark needs a flag', r.returncode == 2)
r = run('delete', '001'); check('delete goes to Trash', r.returncode == 0 and [x['id'] for x in json.loads(run('--json', 'inbox', '--folder', 'Trash').stdout)] == ['001'])
cached = os.path.join(H, 'cache', 'work', 'messages', '001.eml')
r = run('delete', '001', '--purge'); check('purge asks (no tty: needs --yes)', r.returncode == 1 and os.path.exists(cached))
r = run('delete', '001', '--purge', '--yes'); check('purge removes for good', r.returncode == 0 and not os.path.exists(cached) and not any(x['id'] == '001' for x in json.loads(run('--json', 'inbox', '--folder', 'Trash').stdout)))
# rules
r = run('rule', 'add', '--from', 'CAROL@', '--label', 'People', '--action', 'archive'); check('rule add', r.returncode == 0, r.stderr)
r = run('rule', 'add', '--action', 'archive'); check('a rule needs a condition', r.returncode == 1)
r = run('rule', 'add', '--from', 'x', '--action', 'burn'); check('a bad action', r.returncode == 1)
r = run('--json', 'rule', 'list'); check('rule list', json.loads(r.stdout)[0]['label'] == 'People' and json.loads(r.stdout)[0]['id'] == '1', r.stdout)
r = run('rule', 'apply'); check('rule apply', r.returncode == 0 and [x['id'] for x in json.loads(run('--json', 'inbox', '--folder', 'INBOX').stdout)] == [], run('--json', 'inbox').stdout)
check('rule moved carol to Archive', sorted(x['id'] for x in json.loads(run('--json', 'inbox', '--folder', 'Archive').stdout)) == ['002', '003'])
open(os.path.join(inbox, '004.eml'), 'wb').write(b'Date: Thu, 04 Jan 2024 08:00:00 +0000\r\nFrom: carol@example.org\r\nTo: me@example.org\r\nSubject: again\r\n\r\nSecond mail.\r\n')
r = run('sync'); check('a rule runs on sync', '1 new' in r.stdout and any(x['id'] == '004' for x in json.loads(run('--json', 'inbox', '--folder', 'Archive').stdout)), r.stdout)
r = run('rule', 'remove', '1'); check('rule remove', r.returncode == 0 and json.loads(run('--json', 'rule', 'list').stdout) == [])
r = run('rule', 'remove', '9'); check('rule remove of a missing rule', r.returncode == 1)
# export
out_dir = os.path.join(T, 'exp')
r = run('export', '--format', 'eml', '-o', out_dir, '--folder', 'Archive'); check('export eml', r.returncode == 0 and sorted(os.listdir(out_dir)) == ['002.eml', '003.eml', '004.eml'], r.stderr + str(os.listdir(out_dir) if os.path.exists(out_dir) else ''))
r = run('export', '--format=json', '--folder=Archive'); ex = json.loads(r.stdout); check('export json (--name=value)', sorted(x['id'] for x in ex) == ['002', '003', '004'] and ex[0]['body'].startswith('The invoice'), r.stdout[:200])
mb = os.path.join(T, 'x.mbox')
open(os.path.join(inbox, '005.eml'), 'wb').write(b'Date: Fri, 05 Jan 2024 08:00:00 +0000\r\nFrom: dan@example.org\r\nSubject: from line\r\n\r\nFrom me to you\r\nok\r\n'); run('sync')
r = run('export', '--format', 'mbox', '-o', mb, '--folder', 'INBOX'); mtext = open(mb).read()
check('export mbox quotes a From line', mtext.startswith('From dan@example.org Fri, 05 Jan 2024') and '\n>From me to you\n' in mtext, mtext)
r = run('export', '--format', 'pdf'); check('export of an unknown format', r.returncode == 2)
# notify, watch, test, benchmark
r = run('notify', '--unread'); check('notify with unread mail', r.returncode == 0 and 'unread' in r.stdout, r.stdout)
run('mark', '005', '--read'); run('mark', '002', '--read'); run('mark', '003', '--read'); run('mark', '004', '--read')
r = run('notify', '--unread'); check('notify with nothing unread exits 1', r.returncode == 1)
open(os.path.join(inbox, '006.eml'), 'wb').write(b'Date: x\r\nFrom: eve@example.org\r\nSubject: watched\r\n\r\nb\r\n')
r = run('watch', '--count', '1'); check('watch says the new message', r.returncode == 0 and 'new 006  eve@example.org  watched' in r.stdout, r.stdout)
r = run('test', 'connection'); check('test connection (fake)', r.returncode == 0)
r = run('--json', 'benchmark'); check('benchmark', 'sync_ms' in json.loads(r.stdout))
# MIME: encoded words, html, attachments (the messages are made here by Python's email module: the outside tool)
from email.message import EmailMessage
def put(name, msg): open(os.path.join(inbox, name + '.eml'), 'wb').write(msg.as_bytes())
m1 = EmailMessage(); m1['From'] = 'สมชาย <somchai@example.th>'; m1['To'] = 'me@example.org'; m1['Subject'] = 'สวัสดีครับ'; m1['Date'] = 'Mon, 08 Jan 2024 08:00:00 +0000'; m1.set_content('เนื้อหา ไทย\n')
put('101', m1)
m2 = EmailMessage(); m2['From'] = 'shop@example.org'; m2['To'] = 'me@example.org'; m2['Subject'] = 'Offer'; m2['Date'] = 'Mon, 08 Jan 2024 09:00:00 +0000'
m2.set_content('<html><head><style>p{color:red}</style></head><body><script>alert(1)</script><p>Hello &amp; welcome</p><p>Second<br>line</p></body></html>', subtype='html')
put('102', m2)
m3 = EmailMessage(); m3['From'] = 'files@example.org'; m3['To'] = 'me@example.org'; m3['Subject'] = 'Files'; m3['Date'] = 'Mon, 08 Jan 2024 10:00:00 +0000'; m3.set_content('see attached\n')
m3.add_attachment(b'ONE', maintype='application', subtype='octet-stream', filename='../../evil.sh'); m3.add_attachment(b'TWO' * 10, maintype='text', subtype='plain', filename='notes.txt')
put('103', m3)
run('sync')
rows = {x['id']: x for x in json.loads(run('--json', 'inbox', '--folder', 'INBOX').stdout)}
check('encoded words are decoded in the list', rows['101']['from'] == 'สมชาย <somchai@example.th>' and rows['101']['subject'] == 'สวัสดีครับ', str(rows.get('101')))
r = run('--json', 'read', '101'); check('read a Thai message', json.loads(r.stdout)['body'].strip() == 'เนื้อหา ไทย', r.stdout)
r = run('--json', 'read', '102'); b = json.loads(r.stdout)['body']
check('html is made into text without script or style', 'alert' not in b and 'color' not in b and 'Hello & welcome' in b and '<' not in b, repr(b))
r = run('--json', 'read', '103'); rd = json.loads(r.stdout)
check('attachments in read', [x['filename'] for x in rd['attachments']] == ['../../evil.sh', 'notes.txt'] or [x['filename'] for x in rd['attachments']] == ['evil.sh', 'notes.txt'] or len(rd['attachments']) == 2, r.stdout)
r = run('--json', 'attachments', '103'); check('attachments list', len(json.loads(r.stdout)) == 2 and json.loads(r.stdout)[1]['size'] == 30, r.stdout)
save = os.path.join(T, 'saved')
r = run('attachments', '103', '--save', save); files = sorted(os.listdir(save)) if os.path.isdir(save) else []
check('attachments are saved with safe names', r.returncode == 0 and 'notes.txt' in files and len(files) == 2 and not os.path.exists(os.path.join(T, 'evil.sh')) and not os.path.exists(os.path.join(os.path.dirname(T), 'evil.sh')), str(files))
check('saved content', open(os.path.join(save, 'notes.txt'), 'rb').read() == b'TWO' * 10)
r = run('attachments', '103', '--save', save); check('nothing is overwritten', len(os.listdir(save)) == 4, str(os.listdir(save)))
check('saved files are private', oct(os.stat(os.path.join(save, 'notes.txt')).st_mode & 0o777) == '0o600')
# send with an attachment and a Thai subject
att = os.path.join(T, 'report.pdf'); open(att, 'wb').write(b'%PDF-fake' + bytes(range(256)))
r = run('send', '--to', 'dave@example.org', '--subject', 'รายงาน', '--body', 'ไฟล์แนบ', '--attach', att); check('send with an attachment', r.returncode == 0, r.stderr)
outs = sorted(os.listdir(os.path.join(F, 'work', 'OUTBOX')), key=lambda n: int(n.split('.')[0]))
sm2 = email.message_from_bytes(open(os.path.join(F, 'work', 'OUTBOX', outs[-1]), 'rb').read(), policy=email.policy.default)
parts = list(sm2.iter_attachments())
check('sent subject in Thai', sm2['Subject'] == 'รายงาน', str(sm2['Subject']))
check('sent attachment bytes and type', len(parts) == 1 and parts[0].get_filename() == 'report.pdf' and parts[0].get_content() == b'%PDF-fake' + bytes(range(256)) and parts[0].get_content_type() == 'application/pdf')
r = run('send', '--to', 'd@e.org', '--subject', 's', '--body', 'b', '--attach', os.path.join(T, 'nosuchfile')); check('a missing attachment is refused', r.returncode == 1)
big = os.path.join(T, 'big.bin'); open(big, 'wb').write(b'x' * (10485760 + 1))
r = run('send', '--to', 'd@e.org', '--subject', 's', '--body', 'b', '--attach', big); check('an attachment over 10 MB is refused', r.returncode == 1 and 'over 10 MB' in r.stderr)
# help, completion, the standard of the flags
for c in 'account sync inbox read search send folders move delete mark rule export notify watch doctor config test benchmark completion'.split():
    p = run('help', c).stdout
    check('help page of ' + c, p.startswith('USAGE') and 'EXAMPLES' in p and p.count('\n  mailcli') >= 2 and all(len(l) <= 78 for l in p.splitlines()), p[:80])
    check(c + ' --help is the same page', run(c, '--help').stdout == p)
check('help lists every command', all(c in run('help').stdout for c in ['account', 'sync', 'rule', 'export', 'completion']))
r = run('help', 'nosuch'); check('help of an unknown word exits 2', r.returncode == 2 and 'did you mean' in r.stderr or r.returncode == 2)
check('help topics', 'EXIT CODES' in run('help', 'exit-codes').stdout and 'MAILCLI_HOME' in run('help', 'environment').stdout)
r = run('completion', 'bash'); check('completion bash is valid shell', r.returncode == 0 and subprocess.run(['bash', '-n'], input=r.stdout, text=True, capture_output=True).returncode == 0, r.stdout[:200])
check('completion zsh', 'bashcompinit' in run('completion', 'zsh').stdout)
check('completion of another shell', run('completion', 'fish').returncode == 2)
r = run('inbox', '--', '-n'); check('-- ends the flags', r.returncode in (0, 1))
r = run('inbox', '-n'); check('a flag with no value', r.returncode == 2)
r = run('--verbose', 'inbox'); check('verbose goes to stderr only', 'command inbox' in r.stderr and 'command' not in r.stdout)
# the standard
VER = open(os.path.join(os.path.dirname(M), '..', 'VERSION')).read().strip()
check('version', run('--version').stdout.strip() == 'mailcli ' + VER)
check('words', run('--words').stdout.startswith('# mailcli ' + VER + '\n'))
check('help width', all(len(l) <= 38 for l in run('--help').stdout.splitlines()))
r = run('--nope'); check('unknown option exits 2', r.returncode == 2)
r = run('inbox', '-a', 'nosuch'); check('unknown account', r.returncode == 1)
r = run('doctor'); check('doctor', r.returncode == 0 and 'work: fake: ok' in r.stdout, r.stdout)
r = run('config', 'validate'); check('config validate', r.returncode == 0)
r = run('account', 'remove', 'work'); check('remove asks first (no tty: needs --yes)', r.returncode == 1 and 'needs --yes' in r.stderr)
r = run('account', 'remove', 'work', '--yes'); check('remove', r.returncode == 0 and json.loads(run('--json', 'account', 'list').stdout) == [])
r = run('sync'); check('no account: sync says so', r.returncode == 1 and 'no account yet' in r.stderr)
if bad: print('mailcli test: %d checks failed' % bad); sys.exit(1)
print('mailcli test: ok')

# the simple form of account add (owner 2026-12-23): an address alone is enough, Gmail knows its servers, --email=ADDRESS works
import subprocess, tempfile, os as _os, sys as _sys
def _simple_add_test(exe):
    home = tempfile.mkdtemp()
    env = dict(_os.environ, HOME=home)
    def run(*a): return subprocess.run([exe] + list(a), env=env, capture_output=True, text=True)
    r = run('account', 'add', 'me.one@gmail.com'); assert r.returncode == 0 and 'added me_one' in r.stdout, r.stdout + r.stderr
    r = run('account', 'add', 'w', '--email=me@example.org'); assert r.returncode != 0 and 'give the servers' in r.stderr, r.stderr
    r = run('account', 'add', '--name', 'z@yahoo.com'); assert r.returncode == 0 and 'added z' in r.stdout, r.stdout + r.stderr
    r = run('account', 'list'); assert 'me.one@gmail.com' in r.stdout and 'z@yahoo.com' in r.stdout, r.stdout
    r = run('account', 'add', '--email'); assert r.returncode == 2 and 'needs a value' in r.stderr, r.stderr
    print('mailcli simple account add: ok')
if len(_sys.argv) > 1 and _sys.argv[0].endswith('test_mailcli.py') and _os.path.exists(_sys.argv[1]) and 'SIMPLE' in _os.environ.get('MAILCLI_TESTS', 'SIMPLE'):
    _simple_add_test(_sys.argv[1])
