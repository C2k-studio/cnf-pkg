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
    subj = s if i != '003' else 'Folded\r\n  subject'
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
sent = open(os.path.join(F, 'work', 'OUTBOX', '1.eml'), 'rb').read().decode()
check('sent headers', 'From: me@example.org\r\nTo: dave@example.org\r\nSubject: Hi there\r\n' in sent and sent.startswith('Date: ') and sent.split('\r\n')[0].endswith(' +0000'), sent[:200])
import email.utils, datetime
d = email.utils.parsedate_to_datetime(sent.split('\r\n')[0][6:])
check('sent date is valid and now', abs((datetime.datetime.now(datetime.timezone.utc) - d).total_seconds()) < 120, str(d))
check('sent body has CRLF', sent.endswith('\r\n\r\nline one\r\nline two\r\n'), repr(sent[-40:]))
r = run('send', '--to', 'dave@example.org\r\nBcc: x@y.org', '--subject', 'x', '--body', 'b'); check('header injection in --to is refused', r.returncode == 1)
r = run('send', '--to', 'd@e.org', '--subject', 'a\nBcc: x@y.org', '--body', 'b'); check('header injection in subject is refused', r.returncode == 1)
r = run('send', '--to', 'd@e.org', '--subject', 'stdin', stdin='from stdin\n'); check('send from stdin', r.returncode == 0 and 'from stdin' in open(os.path.join(F, 'work', 'OUTBOX', '2.eml')).read())
r = run('send', '--to', 'd@e.org'); check('send needs a subject', r.returncode == 2)
# the standard
check('version', run('--version').stdout.strip() == 'mailcli 0.1.0')
check('words', run('--words').stdout.startswith('# mailcli 0.1.0\n'))
check('help width', all(len(l) <= 38 for l in run('--help').stdout.splitlines()))
r = run('--nope'); check('unknown option exits 2', r.returncode == 2)
r = run('inbox', '-a', 'nosuch'); check('unknown account', r.returncode == 1)
r = run('doctor'); check('doctor', r.returncode == 0 and 'work: fake: ok' in r.stdout, r.stdout)
r = run('config', 'validate'); check('config validate', r.returncode == 0)
r = run('account', 'remove', 'work'); check('remove', r.returncode == 0 and json.loads(run('--json', 'account', 'list').stdout) == [])
r = run('sync'); check('no account: sync says so', r.returncode == 1 and 'no account yet' in r.stderr)
if bad: print('mailcli test: %d checks failed' % bad); sys.exit(1)
print('mailcli test: ok')
