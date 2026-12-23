# mailcli changelog

## 0.1.0
- New tool, stage 1 (MVP without the network): mailcli.jex: account add/list/remove, sync, inbox, read, search, send, doctor, config validate, --json --quiet --verbose; a plain-file cache (index.tsv + messages/ID.eml, private) behind load_index/save_index; a fake backend (a folder of .eml files); checks at the edge (address_ok, name_ok, header injection, ids that are not paths, 1 MB limit); no password in a file. The IMAP and SMTP backends are stubs that say which library is missing.
