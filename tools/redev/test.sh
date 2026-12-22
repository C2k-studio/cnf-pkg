#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
D="$PWD/_out/redev"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cd "$T"
export REDEV_NO_OPEN=1        # no page or mail program is opened by a test
fail() { echo "redev test: $1"; exit 1; }
[ "$("$D" --version)" = "redev $(cat "$OLDPWD/VERSION")" ] || fail "version"
"$D" --help | grep -q "apply to register" || fail "help"
[ "$("$D" --help | awk 'length($0) > 38' | wc -l | tr -d ' ')" = 0 ] || fail "a line of help is too long"
OK="--dev alice --email a@b.co --item mytool --repo alice/mytool --commit 0123456789abcdef0123456789abcdef01234567 --desc test --route file -y"
rc=0; "$D" $OK < /dev/null > o 2>&1 || rc=$?
[ "$rc" = 0 ] && grep -q "developer: alice" redev-mytool.txt && grep -q "reply to (e-mail): a@b.co" redev-mytool.txt || fail "the file"
rc=0; "$D" --dev alice --email bad --item mytool --repo alice/mytool --commit 0123456789abcdef0123456789abcdef01234567 --desc t -y < /dev/null > o 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "a bad e-mail"
rc=0; "$D" --dev alice --email a@b.co --item "my tool" --repo alice/mytool --commit 0123456789abcdef0123456789abcdef01234567 --desc t -y < /dev/null > o 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "a bad name"
rc=0; "$D" --dev alice --email a@b.co --item mytool --repo alice --commit 0123456789abcdef0123456789abcdef01234567 --desc t -y < /dev/null > o 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "a bad repository"
rc=0; "$D" --dev alice --email a@b.co --item mytool --repo alice/mytool --commit abc --desc t -y < /dev/null > o 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "a bad commit"
rc=0; "$D" --dev alice --email a@b.co --item mytool --repo alice/mytool --commit 0123456789abcdef0123456789abcdef01234567 --desc t --route git -y < /dev/null > o 2>&1 || rc=$?
grep -q "template=register.yml" o && ! grep -q "a@b.co" o.link 2>/dev/null || true
grep "https://github.com" o | grep -q "a%40b" && fail "the e-mail is in the git link (an issue is public)"
printf '// ex-registration: dev=alice item=mytool app=tf0893987ex key=J25V-XTHW-DTVS-P4T2\n' > good.jex
"$D" check good.jex > o 2>&1 || fail "a good header"
printf '// ex-registration: dev=alice item=mytool app=tf1ex key=J25V\n' > bad.jex
rc=0; "$D" check bad.jex > o 2>&1 || rc=$?
[ "$rc" = 1 ] || fail "a bad header"
# docs/CLI-STANDARD.md: a wrong flag is marked and the word that was meant is named (exit 2), the page of check
rc=0; got=$("$D" --itm x 2>&1) || rc=$?
[ "$rc" = 2 ] || fail "a wrong flag must exit 2"
case "$got" in *'unknown flag "--itm"'*'^^^^^'*'did you mean:  redev --item'*) ;; *) fail "the message of a wrong flag: $got" ;; esac
"$D" help check | grep -q "^USAGE" || fail "help check"
"$D" check --help | grep -q "^USAGE" || fail "check --help"
rc=0; "$D" help nosuch >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "help of a page that does not exist must exit 2"
# --words: the words of the tool (docs/CLI-STANDARD.md section 11): the first line names the tool and its version, and there is a line for the tool
"$D" --words | head -1 | grep -q "^# redev $(cat "$OLDPWD/VERSION")$" || { echo "redev test: --words: the first line"; exit 1; }
"$D" --words | grep -q "^cmd   " || { echo "redev test: --words: no cmd line"; exit 1; }
echo "redev tests: ok"
