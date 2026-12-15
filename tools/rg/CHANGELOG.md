# rg changelog

## 0.1.3
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.1.2 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.1.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.1.0
* **Added:** the first release: search for text in the files of a folder; `-e`, `-w`, `-E`, `-l`, `-c`, `-C`, `-i`, `-s`, `-H`.
* **Fixed:** none.
