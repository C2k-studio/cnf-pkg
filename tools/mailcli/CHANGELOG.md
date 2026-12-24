# mailcli changelog

## 0.4.1
* **Added: `mailcli auth login ADDRESS` asks when the address is an account already** (the owner's idea, 2026-12-24): `[1] Use existing account  [2] Add another account with a different name  [3] Cancel`; in a script (or with `--yes`) it says which account has the address (exit 1) or, with `--oauth`, logs that account in again; `--name NEW` adds another account with the same address.
* **Added: `mailcli auth status [NAME] [--check] [--json]`** shows the state of each account in four steps: `configured` (the account is in the list), `authenticated` (there is a login to use: an OAuth2 token file, `--pass-cmd` or `MAILCLI_PASSWORD`), `connected` (with `--check`: the IMAP server took the login), `error` (with `--check`: it did not; the reason is in the line and in `detail` of the JSON).
* **Fixed: the browser is opened (`termux-open-url`) only when the output goes to a screen**; `MAILCLI_NO_BROWSER=1` stops it (the tests opened a test address in the browser of a phone).
* **Changed: the loops are written in the form of the owner** (`for i = 0 < n; i++`, 71 loops).
* **Tests:** `test_e2e.py` 14 -> 19 checks (auth status steps and `--check`, `--json`, a repeated address).

## 0.4.0
* **Added: real mail.** `sync` reads INBOX over IMAP (library `imap`: TLS at once on 993, STARTTLS on 143; the newest 200 messages the first time, then only the new ones; the flag \Seen decides which are marked new; ids are `u<uidvalidity>_<uid>`), `send` goes through SMTP (library `smtp`: 465 implicit TLS, 587 STARTTLS), `delete --purge` removes the message on the server too (`\Deleted` + `EXPUNGE`). The certificates are checked.
* **Added: passwords.** `--pass-cmd COMMAND` is run with `sh -c` and its first line is the password; else the variable `MAILCLI_PASSWORD`; else a question with the answer hidden. A password is never written to a file.
* **Added: OAuth2** (`mailcli auth login ADDRESS --oauth [--client-id ID] [--client-secret S] [--paste]`): the code flow with PKCE (S256) and a state check, a listener on `127.0.0.1` for the browser (or `--paste`), `termux-open-url` tried, the tokens in `~/.mailcli/oauth/NAME` (0600), the access token refreshed a minute before it ends, login by XOAUTH2 to IMAP and SMTP; Google and Microsoft endpoints; `account add --auth password|oauth`; the account has a 10th field `auth`. `docs/OAUTH.md` is the lesson (client ID, app password).
* **Added: `MAILCLI_OAUTH_AUTH_URL`, `MAILCLI_OAUTH_TOKEN_URL`, `MAILCLI_TLS`** for a server of your own and for the tests.
* **Fixed: `auth login` took no options** (`--name`, `--imap-host` ... were refused as unknown: the options of `auth` are read by the command like those of `account`).
* **Tests:** `test_e2e.py`, 14 checks: sync by password, inbox, send (the envelope and the message), a second sync finds nothing, a wrong password gives exit 1, the OAuth2 login (address with `client_id`, PKCE S256, `scope`, `state`; the page for the browser; the token file mode; a wrong `state` is refused), sync by XOAUTH2 with a refreshed token; against the fake servers of the library tests with real TLS 1.3. Not tested against Gmail itself (needs an account and a client ID of the owner).

## 0.3.3
* **Added: `mailcli auth login [ADDRESS] [--email ADDRESS]`** (the owner's idea, 2026-12-23): asks `Email address:` when no address is given, then adds the account like `account add` (providers known, flags of `account add` accepted); `auth status` = `account list`; `auth logout NAME` = `account remove NAME` (asks first). `mailcli help auth`; `auth` is in the command list, `--words` and completion.
* **Fixed: `confirm()` refused at a terminal** (`Sys::isatty` gives 0 for a terminal; it was tested with `!= 1`, so every question said "needs --yes in a script" even at the keyboard): `delete --purge`, `account remove` and `auth logout` now ask `[y/n]`.

## 0.3.2
* **Changed: `account` without `add` is understood**: `mailcli account work --email me@example.org`, `mailcli account --email me@gmail.com` and `mailcli account me@gmail.com` do `account add` (the owner typed the first two and got `unknown option`).

## 0.3.1
* **Changed: `mailcli account add` is simple** (the owner, 2026-12-23: "make it easier"): `mailcli account add you@gmail.com` is enough: the name of the account is made from the address, Gmail, Outlook, Yahoo and iCloud know their servers (a note says what the provider asks: an app password or OAuth2); an option can be written `--email ADDRESS` or `--email=ADDRESS`; the word without `--` is the address (it has an @) or the name; `--name you@example.org` is taken as the address; an option without its value says so. The old form `account add NAME --email ADDRESS --imap-host H --smtp-host H` still works.

## 0.3.0
- MIME through the library `mime` (window D, 0.1.0; needs it on J2K_PATH: until it is merged into Jexcmp-libs use ~/lwork/Jcmp-libs/libs): encoded words in From and Subject are read into letters (index_line), `read` shows the text/plain part or the text/html part made safe (html_to_text: no script, no style, no tags, the common entities), attachments are listed in `read` and `--json read`, new command `attachments ID [--save DIR]` (safe_name: the folder part of a name is dropped, no control letters, a dot name changed, never overwrites, file mode 0600, a file over 25 MB is not saved), `send --attach FILE` (repeatable; 10 MB each, 25 MB in all; the type from the extension; MimeBuild writes the message: a Thai subject becomes an encoded word), search looks into the readable text. A MimeMsg is never passed to a function (it moves): helpers take the text.
- build.sh: J2K_PATH defaults to ~/Jcmp-libs/libs.
- test_mailcli.py: the messages with encoded words, html and attachments are made by Python email (the outside tool); the sent messages are read back by Python email.

## 0.2.0
- To the CLI standard (docs/CLI-STANDARD.md): a page for each command (USAGE, text, FLAGS, EXAMPLES, wrapped at 78 columns: page, wrap78, cmd_help), `mailcli help [COMMAND|-a|TOPIC]`, `COMMAND --help`, topics exit-codes, environment, formats; `completion bash|zsh`; `--name=value`, `--`, `-v -q -y -o`, `--no-color`; y/n before a destructive command (confirm; a script needs --yes); a header line at a terminal and none when piped (g_tty). `--help` stays at most 38 columns.
- New commands: folders, move, delete (Trash; --purge overwrites the file with zeros, removes the server copy too, asks first), mark, rule add|list|remove|apply (label, archive, read, delete; run on sync: apply_rules), export eml|json|mbox, notify --unread, watch, test connection, benchmark. The index has a label column (with_col).
- Fix found by the test: Sys::isatty is not 0 for a pipe (a negative error), so a script waited for a y/n answer: compared with 1 now.
- test_mailcli.py: 100+ checks.

## 0.1.0
- New tool, stage 1 (MVP without the network): mailcli.jex: account add/list/remove, sync, inbox, read, search, send, doctor, config validate, --json --quiet --verbose; a plain-file cache (index.tsv + messages/ID.eml, private) behind load_index/save_index; a fake backend (a folder of .eml files); checks at the edge (address_ok, name_ok, header injection, ids that are not paths, 1 MB limit); no password in a file. The IMAP and SMTP backends are stubs that say which library is missing.
