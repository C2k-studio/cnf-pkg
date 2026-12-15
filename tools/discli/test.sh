#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
D="$PWD/_out/discli"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home" XDG_CONFIG_HOME=; mkdir -p "$HOME"; unset DISCLI_TOKEN
fail() { echo "discli test: $1"; exit 1; }
[ "$("$D" --version)" = "discli $(cat VERSION)" ] || fail "version"
"$D" --words | head -1 | grep -q "^# discli $(cat VERSION)$" && "$D" --words | grep -q "^cmd   send " || fail "--words (design 46)"
"$D" --help | grep -q "^USAGE" || fail "help"
rc=0; "$D" >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "no command"
rc=0; "$D" unknown 123 >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "unknown command"
rc=0; "$D" read abc >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "bad channel ID"
rc=0; "$D" send 123 >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "missing text"
rc=0; "$D" read 123 -n 101 >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "bad count"
rc=0; DISCLI_TOKEN= "$D" read 123 >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "missing token"
# the account (no network: a token that is not accepted is not stored), the pages, the wrong word
rc=0; "$D" status >/dev/null 2>&1 || rc=$?
[ "$rc" = 1 ] || fail "status when not logged in must exit 1"
rc=0; "$D" login </dev/null >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "login without a terminal and without DISCLI_TOKEN must exit 2"
[ ! -e "$HOME/.config/discli/config" ] || fail "login stored a file without a token"
"$D" logout | grep -q "not logged in" || fail "logout when not logged in"
rc=0; "$D" read 123 >/dev/null 2>"$T/e.txt" || rc=$?
[ "$rc" = 2 ] && grep -q "not logged in (discli login)" "$T/e.txt" || fail "a command without a token must say: not logged in (discli login)"
for c in login logout status send read watch bot; do
    "$D" help $c > "$T/h1.txt" 2>&1 || fail "help $c does not exit 0"
    "$D" $c --help > "$T/h2.txt" 2>&1 || fail "$c --help does not exit 0"
    cmp -s "$T/h1.txt" "$T/h2.txt" || fail "help $c differs from $c --help"
    grep -q "^USAGE" "$T/h1.txt" || fail "the page of $c has no USAGE"
done
rc=0; got=$("$D" sned 123 hi 2>&1) || rc=$?
[ "$rc" = 2 ] || fail "a wrong command must exit 2"
case "$got" in *'unknown command "sned"'*'^^^^'*'did you mean:  discli send'*) ;; *) fail "the message of a wrong command: $got" ;; esac
rc=0; "$D" help nosuch >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "help of a page that does not exist must exit 2"
echo "discli tests: ok"
