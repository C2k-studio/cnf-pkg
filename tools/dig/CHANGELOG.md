# Changelog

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
