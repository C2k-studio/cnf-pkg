# mailcli changelog

## Unreleased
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
