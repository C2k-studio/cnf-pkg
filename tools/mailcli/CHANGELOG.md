# mailcli changelog

## 0.2.0
- To the CLI standard (docs/CLI-STANDARD.md): a page for each command (USAGE, text, FLAGS, EXAMPLES, wrapped at 78 columns: page, wrap78, cmd_help), `mailcli help [COMMAND|-a|TOPIC]`, `COMMAND --help`, topics exit-codes, environment, formats; `completion bash|zsh`; `--name=value`, `--`, `-v -q -y -o`, `--no-color`; y/n before a destructive command (confirm; a script needs --yes); a header line at a terminal and none when piped (g_tty). `--help` stays at most 38 columns.
- New commands: folders, move, delete (Trash; --purge overwrites the file with zeros, removes the server copy too, asks first), mark, rule add|list|remove|apply (label, archive, read, delete; run on sync: apply_rules), export eml|json|mbox, notify --unread, watch, test connection, benchmark. The index has a label column (with_col).
- Fix found by the test: Sys::isatty is not 0 for a pipe (a negative error), so a script waited for a y/n answer: compared with 1 now.
- test_mailcli.py: 100+ checks.

## 0.1.0
- New tool, stage 1 (MVP without the network): mailcli.jex: account add/list/remove, sync, inbox, read, search, send, doctor, config validate, --json --quiet --verbose; a plain-file cache (index.tsv + messages/ID.eml, private) behind load_index/save_index; a fake backend (a folder of .eml files); checks at the edge (address_ok, name_ok, header injection, ids that are not paths, 1 MB limit); no password in a file. The IMAP and SMTP backends are stubs that say which library is missing.
