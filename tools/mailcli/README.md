# mailcli

An e-mail client for the terminal, written in Jex only. For: a person who reads and sends mail from a shell or a script. Assumes nothing. **Stages 1 and 2** (the cache, the commands, the rules and the export): it works today with a test backend (`fake`); the real IMAP and SMTP come when the libraries `imap`, `smtp` and `mime` exist (window D).

```
mailcli account add work --email me@example.org --backend fake
mailcli sync                    # new messages into the local cache
mailcli inbox -n 10             # the newest first; * marks an unread one
mailcli read 003                # one message
mailcli search invoice          # all the words, in the sender, subject and body
mailcli send --to you@example.org --subject Hi --body "hello"
mailcli --json inbox            # for another program
```
**Has:** the commands `folders move delete mark rule export notify watch test benchmark completion help`, accounts (a name, an address, a backend; `account add|list|remove`), a plain-file cache in `~/.mailcli` (private, 0700; works offline), `sync`, `inbox [--unread] [-n N]`, `read`, `search`, `send` (the body from `--body`, `--file` or the standard input), `--json`, `--quiet`, `doctor`, `config validate`. Security from the start: no password is ever written to a file (`--password` is refused; a command that prints it, `--pass-cmd`, will be used by the real backends), a header injection through `--to` or `--subject` is refused, a message id is a plain name (no path), the accounts file is 0600.
**Also:** MIME through the library `mime`: Thai and other encoded headers, HTML mail shown as safe text, `attachments ID [--save DIR]`, `send --attach FILE`.
**Real mail (0.4.0):** `account add you@gmail.com`, then `sync` (IMAP over TLS, the newest 200 messages), `send` (SMTP over TLS or STARTTLS), `delete --purge` (also on the server). Login by an **app password** (`--pass-cmd "pass show mail"`, the variable `MAILCLI_PASSWORD`, or asked and not shown, never kept in a file) or by **OAuth2** (`mailcli auth login you@gmail.com --oauth`, see `docs/OAUTH.md`; `mailcli auth status --check` shows `configured`, `authenticated`, `connected` or `error` for each account: the code flow with PKCE, tokens refreshed by themselves, kept in `~/.mailcli/oauth/NAME` with mode 0600).
**Not yet:** POP3, folders other than INBOX for `sync`, SQLite storage (the cache sits behind small functions so that the backend can change by a line of the configuration), forward and vacation rules, folders on the server, `fish` completion, a plugin system.

## Install
```
cnf install mailcli
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s mailcli     # with curl
```

## A short lesson
1. `mailcli account add me --email me@example.org --backend fake` makes an account for the test server (a folder `MAILCLI_FAKE/me/INBOX/` of `.eml` files).
2. `mailcli sync` then `mailcli inbox` shows what came.
3. `mailcli --json inbox | …` hands the list to another program.

Test: `sh test.sh` (100+ checks and `test_e2e.py`: 14 checks against fake IMAP / SMTP / OAuth2 servers with real TLS 1.3, run when `~/Jcmp-libs/tests` is there; the fake server is a folder of `.eml` files written by the test, the expected values are worked out by hand).
License: MPL-2.0.
