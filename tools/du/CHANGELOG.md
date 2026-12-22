# Changelog

## 0.1.4
* **Changed: the lines of `du --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.3
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.1.2 (2026-12-13)
* **Added: a wrong option or command** is marked with `^`, the word that was meant is named, the valid words are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.1.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.1.0
* first release: sizes of folders (-h -s -d -a -t -b)
