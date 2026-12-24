# Changelog

## Unreleased
* **Changed: the 11 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.6
* **Fixed: a program that waits for the app ends when the session dies** (the terminal is closed) instead of hanging (library exapi 0.1.5: a request to the app watches the terminal). `tools/_gh/check_ctrlc.py` checks Ctrl-C and a dead session on 16 commands: all end within 3 s and leave no process behind.

## 0.1.5
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.4
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.1.3 (2026-12-15)
* **Added: a spinner while the server answers** (library busy; a terminal only; nothing in a pipe).

## 0.1.2 (2026-12-13)
* **Added: a wrong option** is marked with `^`, the word that was meant is named, the options are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.1.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.1.0
* **Added:** the first release: A, AAAA, MX, NS, TXT, CNAME, SOA, PTR and ANY by UDP, `@server`, `+short`, `-x`, `-t`, `-p`.
