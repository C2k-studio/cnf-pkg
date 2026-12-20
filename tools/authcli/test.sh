#!/bin/sh
# authcli: the codes of the RFC 6238 test table (SHA-1, SHA-256, SHA-512), the same codes as Python for other secrets, the vault (add, list, remove,
# lock with a passphrase, a wrong passphrase, a changed file), the otpauth:// text
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
[ "$(./_out/authcli --version)" = "authcli $(cat VERSION)" ] || { echo "authcli test: --version differs from VERSION"; exit 1; }
[ "$(./_out/authcli --words | head -1)" = "# authcli $(cat VERSION)" ] && ./_out/authcli --words | grep -q "^cmd   add " || { echo "authcli test: --words (design 46)"; exit 1; }
./_out/authcli --help > /dev/null || { echo "authcli test: --help"; exit 1; }
A="$PWD/_out/authcli"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export AUTHCLI_DIR="$T/vault"
b32() { python3 -I -c "import base64,sys;print(base64.b32encode(sys.argv[1].encode()).decode())" "$1"; }
S1=$(b32 12345678901234567890)
S256=$(b32 12345678901234567890123456789012)
S512=$(b32 1234567890123456789012345678901234567890123456789012345678901234)
chk() { got=$(AUTHCLI_NOW=$2 "$A" now "$1" --digits 8 ${4:+--algo $4} | cut -d' ' -f1); [ "$got" = "$3" ] || { echo "authcli test: RFC 6238 $4 time $2: got $got, wanted $3"; exit 1; }; }
chk $S1 59 94287082;           chk $S1 1111111109 07081804;  chk $S1 1111111111 14050471; chk $S1 1234567890 89005924
chk $S1 2000000000 69279037;   chk $S1 20000000000 65353130
chk $S256 59 46119246 sha256;  chk $S256 1111111109 68084774 sha256; chk $S256 20000000000 77737706 sha256
chk $S512 59 90693936 sha512;  chk $S512 1111111109 25091201 sha512; chk $S512 20000000000 47863826 sha512
# other secrets and times against Python (6 digits, and an odd secret with spaces and lower case)
python3 -I - "$A" <<'PY' || { echo "authcli test: codes differ from Python"; exit 1; }
import sys,hmac,hashlib,struct,base64,subprocess,os,random
random.seed(7)
def totp(key,t,digits=6,period=30,algo=hashlib.sha1):
    h=hmac.new(key,struct.pack('>Q',t//period),algo).digest(); o=h[-1]&15
    return str((struct.unpack('>I',h[o:o+4])[0]&0x7fffffff)%10**digits).zfill(digits)
for i in range(25):
    key=bytes(random.randrange(256) for _ in range(random.choice([10,16,20,33,70])))
    t=random.randrange(10**9,2*10**9)
    sec=base64.b32encode(key).decode().rstrip('=')
    d=random.choice([6,7,8]); p=random.choice([30,60])
    algo=random.choice(['sha1','sha256','sha512'])
    env=dict(os.environ,AUTHCLI_NOW=str(t))
    out=subprocess.run([sys.argv[1],'now',sec.lower(),'--digits',str(d),'--period',str(p),'--algo',algo],env=env,capture_output=True,text=True).stdout.split()[0]
    want=totp(key,t,d,p,getattr(hashlib,algo))
    assert out==want,(i,algo,d,p,out,want)
PY
# the vault, without a lock
"$A" add github "$S1" > /dev/null || { echo "authcli test: add"; exit 1; }
"$A" add work JBSWY3DPEHPK3PXP --digits 8 --period 60 > /dev/null
"$A" list | grep -q "github" || { echo "authcli test: list"; exit 1; }
"$A" list | grep -q "^work  \[totp\]" || { echo "authcli test: list shows the kind"; exit 1; }
[ "$(AUTHCLI_NOW=59 "$A" code github | cut -d' ' -f1)" = "287082" ] || { echo "authcli test: code of github at 59 (the last 6 of 94287082)"; exit 1; }
AUTHCLI_NOW=59 "$A" code | grep -c . | grep -q 2 || { echo "authcli test: code of all"; exit 1; }
AUTHCLI_NOW=59 "$A" git 2>/dev/null | grep -q github || { echo "authcli test: a part of a name"; exit 1; }
[ "$(stat -c %a "$T/vault/vault")" = "600" ] || { echo "authcli test: the vault must be mode 600"; exit 1; }
"$A" add-uri 'otpauth://totp/GitHub:me%40mail.com?secret=jbswy3dpehpk3pxp&issuer=GitHub&digits=7&period=45' > /dev/null || { echo "authcli test: add-uri"; exit 1; }
"$A" list | grep -q "^GitHub:me@mail.com  \[totp\]" || { echo "authcli test: add-uri name and kind"; exit 1; }
AUTHCLI_NOW=100 "$A" code GitHub:me | grep -q "45s\|[0-9]*s  GitHub" || { echo "authcli test: add-uri period"; exit 1; }
"$A" remove work > /dev/null; if "$A" code work 2>/dev/null; then echo "authcli test: removed account still there"; exit 1; fi
if "$A" add bad "0189" --kind totp 2>/dev/null; then echo "authcli test: a secret that is not base32 must be refused as a two-step key"; exit 1; fi
"$A" remove bad --yes >/dev/null 2>&1 || true
# the lock
AUTHCLI_PASS=secret1 "$A" passwd > /dev/null || { echo "authcli test: passwd"; exit 1; }
head -c 6 "$T/vault/vault" | grep -q AUTHJ1 || { echo "authcli test: the vault must be locked"; exit 1; }
grep -q JBSWY3DPEHPK3PXP "$T/vault/vault" && { echo "authcli test: the secret is visible in a locked vault"; exit 1; }
[ "$(AUTHCLI_PASS=secret1 AUTHCLI_NOW=59 "$A" code github | cut -d' ' -f1)" = "287082" ] || { echo "authcli test: code from a locked vault"; exit 1; }
if AUTHCLI_PASS=wrong "$A" list > /dev/null 2>&1; then echo "authcli test: a wrong passphrase must fail"; exit 1; fi
cp "$T/vault/vault" "$T/vault/vault.bak"
python3 -I -c "
d=bytearray(open('$T/vault/vault','rb').read()); d[60]^=1; open('$T/vault/vault','wb').write(d)"
if AUTHCLI_PASS=secret1 "$A" list > /dev/null 2>&1; then echo "authcli test: a changed vault must be refused"; exit 1; fi
cp "$T/vault/vault.bak" "$T/vault/vault"
AUTHCLI_PASS=secret1 "$A" add more JBSWY3DPEHPK3PXP > /dev/null || { echo "authcli test: add to a locked vault"; exit 1; }
head -c 6 "$T/vault/vault" | grep -q AUTHJ1 || { echo "authcli test: still locked after add"; exit 1; }
AUTHCLI_PASS="" "$A" passwd > /dev/null 2>&1 || true
# for other programs: --raw gives only the digits
[ "$(AUTHCLI_PASS=secret1 AUTHCLI_NOW=59 "$A" code github --raw)" = "287082" ] || { echo "authcli test: --raw"; exit 1; }
[ "$(AUTHCLI_PASS=secret1 AUTHCLI_NOW=59 "$A" github --raw)" = "287082" ] || { echo "authcli test: --raw with the short way"; exit 1; }
# a picture of the QR code of a site: scan keeps the account (the code is the same as from the secret)
python3 -I - <<'PY' || { echo "authcli test: Python needs the qrcode module for the test of scan (pip install qrcode)"; exit 1; }
import qrcode
q = qrcode.QRCode(box_size=6, border=4); q.add_data('otpauth://totp/Site:me?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ&issuer=Site'); q.make(fit=True)
im = q.make_image(fill_color='black', back_color='white').convert('RGB')
im.save('qr.png'); im.save('qr.jpg', quality=70, subsampling=2)
q2 = qrcode.QRCode(box_size=6, border=4); q2.add_data('just some text'); q2.make(fit=True)
q2.make_image(fill_color='black', back_color='white').save('text.png')
PY
export AUTHCLI_DIR="$T/vault2"
"$A" scan qr.jpg > /dev/null || { echo "authcli test: scan of a JPEG"; exit 1; }
[ "$(AUTHCLI_NOW=59 "$A" code Site:me --raw)" = "287082" ] || { echo "authcli test: the code of the scanned account"; exit 1; }
"$A" scan qr.png > /dev/null || { echo "authcli test: scan of a PNG"; exit 1; }
if "$A" scan text.png > /dev/null 2>&1; then echo "authcli test: a QR code that is not otpauth must be refused"; exit 1; fi
# ---- sync: an encrypted copy in a private repository of GitHub (a pretend GitHub: fake_github.py)
SY="$T/sync"; mkdir -p "$SY/srv"
python3 -I fake_github.py "$SY/srv" > "$SY/port" &
GPID=$!; trap 'kill $GPID 2>/dev/null || true; rm -rf "$T"' EXIT
i=0; while [ ! -s "$SY/port" ]; do i=$((i+1)); [ $i -lt 100 ] || { echo "authcli test: no pretend GitHub"; exit 1; }; sleep 0.05; done
export AUTHCLI_GITHUB_API="http://127.0.0.1:$(cat "$SY/port")" AUTHCLI_PASS=pw-one
fail() { echo "authcli test (sync): $1"; exit 1; }
SECRET=JBSWY3DPEHPK3PXP
# device A
export AUTHCLI_DIR="$SY/a"; "$A" add github $SECRET > /dev/null
rc=0; out=$(AUTHCLI_TOKEN=tok-good "$A" sync setup github me/private-repo 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q "auth password" || fail "an unlocked vault must not be synced: $out"
"$A" passwd > /dev/null
rc=0; out=$(AUTHCLI_TOKEN=tok-good "$A" sync setup github me/public-repo 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -qi "public" || fail "a public repository is refused: $out"
rc=0; out=$(AUTHCLI_TOKEN=tok-bad "$A" sync setup github me/private-repo 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q "401" || fail "a wrong token says 401: $out"
AUTHCLI_TOKEN=tok-good "$A" sync setup github me/private-repo > /dev/null || fail "setup"
grep -q "tok-good" "$SY/a/sync.cfg" && fail "the token must not be in the clear"
out=$("$A" sync 2>&1) || fail "the first sync: $out"; echo "$out" | grep -qi "pushed" || fail "the first sync pushes: $out"
[ -s "$SY/srv/stored" ] || fail "nothing was stored"
head -c 6 "$SY/srv/stored" | grep -q "AUTHJ1" || fail "what is stored is the locked vault"
grep -q "$SECRET\|github" "$SY/srv/stored" && fail "the secret or the name is in the clear on the server"
# device B: a new device, the same passphrase: the accounts come
export AUTHCLI_DIR="$SY/b"
AUTHCLI_TOKEN=tok-good "$A" sync setup github me/private-repo > /dev/null || fail "setup on B"
out=$("$A" sync 2>&1) || fail "sync on B: $out"
[ "$(AUTHCLI_NOW=59 "$A" code github --raw)" = "$(AUTHCLI_DIR="$SY/a" AUTHCLI_NOW=59 "$A" code github --raw)" ] || fail "the same code on B"
"$A" add gitlab MFRGGZDFMZTWQ2LK > /dev/null; "$A" sync > /dev/null || fail "B pushes gitlab"
export AUTHCLI_DIR="$SY/a"; "$A" sync > /dev/null || fail "A pulls"
"$A" list | grep -q "^gitlab" || fail "gitlab came to A"
# the same name with another secret on both: both are kept
"$A" add shared GEZDGNBVGY3TQOJQ > /dev/null; export AUTHCLI_DIR="$SY/b"; "$A" add shared NBSWY3DPEB3W64TM > /dev/null
"$A" sync > /dev/null || fail "B pushes shared"; export AUTHCLI_DIR="$SY/a"; "$A" sync > /dev/null || fail "A merges shared"
[ "$("$A" list | grep -c '^shared')" = 2 ] && "$A" list | grep -q "shared (imported)" || fail "two accounts of one name are both kept: $("$A" list)"
# a wrong passphrase on a third device: nothing is changed there
export AUTHCLI_DIR="$SY/c"; AUTHCLI_TOKEN=tok-good AUTHCLI_PASS=other-pass "$A" sync setup github me/private-repo > /dev/null 2>&1 || true
rc=0; out=$(AUTHCLI_PASS=other-pass "$A" sync 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -qi "passphrase" || fail "the wrong passphrase is said: $out"
[ ! -s "$SY/c/vault" ] || fail "the wrong passphrase must change nothing"
# sync off forgets the setup
export AUTHCLI_DIR="$SY/b"; "$A" sync off > /dev/null && [ ! -e "$SY/b/sync.cfg" ] || fail "sync off"
rc=0; "$A" sync >/dev/null 2>&1 || rc=$?; [ $rc = 1 ] || fail "sync without a setup ($rc)"
# ---- sync with SUPABASE (a pretend Supabase: fake_supabase.py): the same locked vault in one row of a table
SB="$T/supa"; mkdir -p "$SB/srv"
python3 -I fake_supabase.py "$SB/srv" > "$SB/port" &
SPID=$!; trap 'kill $GPID $SPID 2>/dev/null || true; rm -rf "$T"' EXIT
i=0; while [ ! -s "$SB/port" ]; do i=$((i+1)); [ $i -lt 100 ] || { echo "authcli test: no pretend Supabase"; exit 1; }; sleep 0.05; done
SURL="http://127.0.0.1:$(cat "$SB/port")"
export AUTHCLI_SUPABASE_KEY=anon-key-123 AUTHCLI_SUPABASE_EMAIL=me@example.org AUTHCLI_SUPABASE_PASSWORD=good-pass
export AUTHCLI_DIR="$SB/a"; "$A" add github $SECRET > /dev/null
"$A" sync help supabase | grep -q "create policy" || fail "the help of supabase has the SQL"
"$A" sync help supabase | awk 'length($0) > 38 && /auth\.uid|create|alter/ { bad=1 } END { exit bad }' || fail "the SQL is in short lines (a long line is cut by the screen when it is copied: owner, 2026-12-19)"
rc=0; out=$("$A" sync setup supabase "$SURL" 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q "auth password" || fail "an unlocked vault must not be synced to Supabase: $out"
"$A" passwd > /dev/null
rc=0; out=$("$A" sync setup supabase http://example.org 2>&1) || rc=$?; [ $rc = 2 ] && echo "$out" | grep -q "https" || fail "an address that is not https is refused: $out"
rc=0; out=$(AUTHCLI_SUPABASE_PASSWORD=wrong "$A" sync setup supabase "$SURL" 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q "400" || fail "a wrong password is said: $out"
rc=0; out=$(AUTHCLI_SUPABASE_KEY=bad "$A" sync setup supabase "$SURL" 2>&1) || rc=$?; [ $rc = 1 ] || fail "a wrong key fails: $out"
"$A" sync setup supabase "$SURL" > /dev/null || fail "setup supabase"
grep -q "good-pass\|anon-key" "$SB/a/sync.cfg" && fail "the key and the password must not be in the clear"
out=$("$A" sync 2>&1) || fail "the first sync with Supabase: $out"; echo "$out" | grep -qi "pushed" || fail "the first sync pushes: $out"
head -c 6 "$SB/srv/stored" | grep -q "AUTHJ1" || fail "what Supabase holds is the locked vault"
grep -q "$SECRET\|github" "$SB/srv/stored" && fail "the secret or the name is in the clear in Supabase"
export AUTHCLI_DIR="$SB/b"
"$A" sync setup supabase "$SURL" > /dev/null || fail "setup on B"
out=$("$A" sync 2>&1) || fail "sync on B: $out"
[ "$(AUTHCLI_NOW=59 "$A" code github --raw)" = "$(AUTHCLI_DIR="$SB/a" AUTHCLI_NOW=59 "$A" code github --raw)" ] || fail "the same code on B (Supabase)"
"$A" add gitlab MFRGGZDFMZTWQ2LK > /dev/null; "$A" sync > /dev/null || fail "B pushes gitlab (Supabase)"
export AUTHCLI_DIR="$SB/a"; "$A" sync > /dev/null || fail "A pulls (Supabase)"
"$A" list | grep -q "^gitlab" || fail "gitlab came to A (Supabase)"
# another user of the same project does not see this row
export AUTHCLI_DIR="$SB/o" AUTHCLI_SUPABASE_EMAIL=other@example.org AUTHCLI_SUPABASE_PASSWORD=other-pass
"$A" add mine $SECRET > /dev/null; "$A" passwd > /dev/null
"$A" sync setup supabase "$SURL" > /dev/null || fail "setup of another user"
"$A" sync > /dev/null || fail "another user syncs"
"$A" list | grep -q "^github\|^gitlab" && fail "another user must not see the accounts of the first one"
python3 -I test_box.py "$A" || fail "the box of sync help supabase (test_box.py)"
rc=0; out=$(AUTHCLI_DIR="$SB/a" AUTHCLI_SUPABASE_EMAIL=me@example.org AUTHCLI_SUPABASE_PASSWORD=good-pass "$A" sync setup supabase "$SURL/rest/v1/" 2>&1) || rc=$?; [ $rc = 0 ] || fail "an address with /rest/v1/ at the end (as the page Data API shows it) must be cut to the project: $out"
# the shared project is NOT in the source (git) and IS in the program when shared.local was there at the build
[ -f shared.local ] && { k=$(sed -n 's/^key=//p' shared.local | head -1); u=$(sed -n 's/^url=//p' shared.local | head -1); grep -qF "$k" authcli.jex && fail "the key of the shared project must not be in the source"; grep -qF "$u" authcli.jex && fail "the address of the shared project must not be in the source"; } || true
grep -q "sb_publishable_" authcli.jex && fail "the shared project must not be in the source"
if [ -f shared.local ]; then env -u AUTHCLI_SHARED_URL -u AUTHCLI_SHARED_KEY "$A" sync shared | grep -qF "$(sed -n 's/^url=//p' shared.local | head -1)" || fail "the shared project must be built into the program"; else env -u AUTHCLI_SHARED_URL -u AUTHCLI_SHARED_KEY "$A" sync shared | grep -q "no shared project" || fail "without shared.local there is no shared project"; fi
# the shared project: the address and the key come from the variables (the program has its own built in: shared.local), the user is made when it is not known
export AUTHCLI_DIR="$SB/s" AUTHCLI_SUPABASE_EMAIL=shared1@example.org AUTHCLI_SUPABASE_PASSWORD=sharedpw1 AUTHCLI_SHARED_URL="$SURL" AUTHCLI_SHARED_KEY=anon-key-123
"$A" add sh $SECRET > /dev/null; "$A" passwd > /dev/null
out=$("$A" sync setup supabase --shared 2>&1) || fail "setup --shared: $out"
echo "$out" | grep -q "is made in Supabase" || fail "--shared makes the user: $out"
"$A" sync test | grep -q "^sync is ready" || fail "sync test of the shared project"
"$A" sync info 2>/dev/null | grep -q "^key=anon-key-123" || fail "sync info shows the address and the public key"
"$A" sync info 2>&1 | grep -q "sharedpw1" && fail "sync info must not show the password"
unset AUTHCLI_SHARED_URL AUTHCLI_SHARED_KEY
# a table without rights for the logged in role (Supabase answers 403): the message says what to run
export AUTHCLI_DIR="$SB/q" AUTHCLI_SUPABASE_EMAIL=noaccess@example.org AUTHCLI_SUPABASE_PASSWORD=no-pass-1 AUTHCLI_SUPABASE_KEY=anon-key-123
"$A" add qq $SECRET > /dev/null; "$A" passwd > /dev/null
"$A" sync setup supabase "$SURL" > /dev/null 2>&1 || true
out=$("$A" sync 2>&1) || true
echo "$out" | grep -q "grant select, insert, update, delete on table authj_vault to authenticated" || fail "403 says what to grant: $out"
"$A" sync help supabase | grep -q "to authenticated;" || fail "the SQL has the grant"
# sync test says every step; a user that is not there is made with --signup (no dashboard); the address may come from AUTHCLI_SUPABASE_URL
export AUTHCLI_DIR="$SB/a" AUTHCLI_SUPABASE_EMAIL=me@example.org AUTHCLI_SUPABASE_PASSWORD=good-pass
"$A" sync test | grep -q "^ok    login of me@example.org" || fail "sync test: the login step"
"$A" sync test | grep -q "^sync is ready" || fail "sync test: ready"
export AUTHCLI_DIR="$SB/n" AUTHCLI_SUPABASE_EMAIL=new@example.org AUTHCLI_SUPABASE_PASSWORD=new-pass-1
"$A" add nn $SECRET > /dev/null; "$A" passwd > /dev/null
rc=0; out=$("$A" sync setup supabase "$SURL" 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q "400" || fail "a user that is not there is refused without --signup: $out"
out=$(AUTHCLI_SUPABASE_URL="$SURL" "$A" sync setup supabase --signup 2>&1) || fail "setup with --signup and the address from the variable: $out"
echo "$out" | grep -q "is made in Supabase" || fail "the sign up is told: $out"
"$A" sync test | grep -q "^sync is ready" || fail "sync test after the sign up"
unset AUTHCLI_SUPABASE_KEY AUTHCLI_SUPABASE_EMAIL AUTHCLI_SUPABASE_PASSWORD
# ---- export and import (the other way: the file goes where you like: cnf share FILE)
export AUTHCLI_DIR="$SY/e1"; "$A" add keep $SECRET > /dev/null
rc=0; "$A" export "$SY/x.vault" >/dev/null 2>&1 || rc=$?; [ $rc = 1 ] || fail "an unlocked vault must not be exported ($rc)"
"$A" passwd > /dev/null; "$A" export "$SY/x.vault" > /dev/null || fail "export"
head -c 6 "$SY/x.vault" | grep -q AUTHJ1 && ! grep -q "$SECRET" "$SY/x.vault" || fail "the export is locked"
export AUTHCLI_DIR="$SY/e2"; "$A" passwd > /dev/null; "$A" import "$SY/x.vault" > /dev/null || fail "import"
"$A" list | grep -q "^keep" || fail "the account was imported"
out=$("$A" import "$SY/x.vault") ; echo "$out" | grep -q "nothing new" || fail "the second import adds nothing: $out"
rc=0; AUTHCLI_PASS=wrong "$A" import "$SY/x.vault" >/dev/null 2>&1 || rc=$?; [ $rc = 1 ] || fail "a wrong passphrase for the import ($rc)"
# docs/CLI-STANDARD.md: a page for every command, a word that is no command and no account is marked with the word that was meant (exit 2)
PG=$(mktemp -d)
for c in add add-uri code list remove now scan passwd export import sync; do
    "$A" help $c > "$PG/h1.txt" 2>&1 || fail "help $c does not exit 0"
    "$A" $c --help > "$PG/h2.txt" 2>&1 || fail "$c --help does not exit 0"
    cmp -s "$PG/h1.txt" "$PG/h2.txt" || fail "help $c differs from $c --help"
    grep -q "^USAGE" "$PG/h1.txt" || fail "the page of $c has no USAGE"
done
rm -rf "$PG"
rc=0; got=$("$A" lsit 2>&1) || rc=$?
[ "$rc" = 2 ] || fail "a word that is no command and no account must exit 2 (got $rc)"
case "$got" in *'"lsit" is not a command'*'^^^^'*'did you mean:  authcli list'*) ;; *) fail "the message of a wrong word: $got" ;; esac
rc=0; "$A" help nosuch >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "help of a page that does not exist must exit 2"
sh test_new.sh || exit 1
echo "authcli tests passed"
