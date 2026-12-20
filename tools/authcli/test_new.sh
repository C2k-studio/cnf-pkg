#!/bin/sh
# authcli: the new words: auth login / status / logout / password / forget, add with a paste (a pipe), edit, get, list --json, history (no code in it), remove,
# a help page without the password, the copy of the vault of authj
set -eu
cd "$(dirname "$0")"
A="$PWD/_out/authcli"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export AUTHCLI_DIR="$T/v"
fail() { echo "authcli test (new): $1"; exit 1; }
# the first login: the name, the email (typed), the password (given by AUTHCLI_PASS here)
out=$(printf 'Mia\nmia@example.org\n' | AUTHCLI_PASS=pw1234 "$A" auth login) || fail "login: $out"
echo "$out" | grep -q "logged in as Mia <mia@example.org>" || fail "login says who: $out"
head -c 6 "$T/v/vault" | grep -q AUTHJ1 || fail "the vault must be locked by the password"
export AUTHCLI_PASS=pw1234
"$A" auth status | grep -q "^name      Mia" || fail "status: the name"
"$A" auth status --json | python3 -I -c "import json,sys; d=json.load(sys.stdin); assert d['name']=='Mia' and d['email']=='mia@example.org' and d['locked'] is True and d['keys']==0" || fail "status --json"
# add: the code is pasted (here: a pipe)
printf 'ghp_SECRETTOKEN1234567890\n' | "$A" add gh-token --description "for gh" >/dev/null || fail "add by a pipe"
"$A" list | grep -q "^gh-token  \[token\]" || fail "list shows the kind"
"$A" list | grep -q "for gh" || fail "list shows the description"
"$A" list | grep -q "SECRETTOKEN" && fail "list must never show a code"
[ "$("$A" get gh-token)" = "ghp_SECRETTOKEN1234567890" ] || fail "get"
"$A" list --json | python3 -I -c "import json,sys; d=json.load(sys.stdin); assert d[0]['name']=='gh-token' and d[0]['kind']=='token' and d[0]['description']=='for gh' and 'code' not in d[0]" || fail "list --json"
# a several-line paste
printf 'line one\nline two\n' | "$A" add multi --kind note >/dev/null || fail "add a note of two lines"
[ "$("$A" get multi | wc -l)" = "2" ] || fail "a pasted note of two lines must stay two lines"
# edit: the name, the description, a new code from a pipe-less run is a screen thing (--code needs a paste); the kind
"$A" edit gh-token --name gh --description "my github key" >/dev/null || fail "edit"
"$A" list | grep -q "^gh  \[token\]" || fail "edit renamed"
"$A" list | grep -q "my github key" || fail "edit described"
rc=0; "$A" edit nosuch --name x >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || fail "edit of a missing key must exit 1 (got $rc)"
rc=0; "$A" edit gh >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || fail "edit with nothing to change must exit 2 (got $rc)"
# a two-step key by a secret: the kind is found; the digits come
"$A" add bank JBSWY3DPEHPK3PXP >/dev/null
"$A" list | grep -q "^bank  \[totp\]" || fail "a base32 secret is a two-step key"
AUTHCLI_NOW=59 "$A" code bank | grep -q "bank" || fail "code of a totp key"
# the history: what was done, never a code
h=$("$A" history)
for w in login add edit; do echo "$h" | grep -q "  $w" || fail "history has no $w: $h"; done
echo "$h" | grep -q "SECRETTOKEN\|JBSWY3DPEHPK3PXP" && fail "the history must never hold a code"
"$A" history -n 1 | grep -c . | grep -q '^1$' || fail "history -n 1"
"$A" history --json | python3 -I -c "import json,sys; d=json.load(sys.stdin); assert len(d)>=4 and 'action' in d[0]" || fail "history --json"
# remove
"$A" remove multi --yes >/dev/null || fail "remove"
"$A" list | grep -q "^multi" && fail "removed must be gone"
# the pages and the words never open the vault: no password, a wrong one
for c in "sync help supabase" "help add" "--words" "--version" "add --help"; do
  AUTHCLI_PASS=wrong "$A" $c >/dev/null 2>&1 || fail "'$c' must not need the password"
done
# the session: after login with no AUTHCLI_PASS the commands do not ask
unset AUTHCLI_PASS
printf 'pw1234\n' | "$A" auth login >/dev/null 2>&1 || true
rc=0; "$A" list >/dev/null 2>&1 </dev/null || rc=$?
# (without a terminal the password cannot be asked; with the session file it is not needed)
[ "$rc" = 0 ] || fail "after auth login the commands must not ask the password (got $rc)"
"$A" auth logout >/dev/null
rc=0; "$A" list >/dev/null 2>&1 </dev/null || rc=$?
[ "$rc" != 0 ] || fail "after auth logout the vault must ask the password again"
export AUTHCLI_PASS=pw1234
# forget: the old file is kept, the vault is empty
out=$(printf 'no\n' | "$A" auth forget 2>&1) || true
[ -f "$T/v/vault" ] || fail "forget without the word FORGET must keep the vault"
printf 'FORGET\n' | "$A" auth forget >/dev/null 2>&1 || fail "forget"
[ -f "$T/v/vault.old" ] || fail "forget must keep vault.old"
[ -f "$T/v/vault" ] && fail "forget must remove the vault"
# the vault of authj is copied the first time
H=$(mktemp -d); mkdir "$H/.authj"
AUTHJ_DIR="$H/.authj" true
printf 'github\tJBSWY3DPEHPK3PXP\t6\t30\tsha1\n' > "$H/.authj/vault"
out=$(env -u AUTHCLI_DIR HOME="$H" AUTHCLI_PASS= "$A" list 2>&1)
echo "$out" | grep -q "github  \[totp\]" || fail "the vault of authj must be read: $out"
[ -f "$H/.authcli/vault" ] || fail "the vault of authj must be copied to ~/.authcli"
[ -f "$H/.authj/vault" ] || fail "the old vault must stay"
# after forget the vault of authj does not come back by itself (owner, 2026-12-20: the login asked the old passphrase again)
printf 'FORGET\n' | env -u AUTHCLI_DIR HOME="$H" AUTHCLI_PASS= "$A" auth forget >/dev/null 2>&1 || fail "forget of the copied vault"
out=$(env -u AUTHCLI_DIR HOME="$H" AUTHCLI_PASS= "$A" list 2>&1) || true
[ -f "$H/.authcli/vault" ] && fail "after forget the vault of authj must not be copied again: $out"
rm -rf "$H"
echo "authcli test (new): ok"
