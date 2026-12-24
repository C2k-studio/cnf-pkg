# Changelog

## Unreleased
* **Changed: the 3 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.7
* **Changed: the lines of `nc --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.6
* **Fixed: a program that waits for the app ends when the session dies** (the terminal is closed) instead of hanging (library exapi 0.1.5: a request to the app watches the terminal). `tools/_gh/check_ctrlc.py` checks Ctrl-C and a dead session on 16 commands: all end within 3 s and leave no process behind.

## 0.1.5
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.4
* **Added: `-v`** (says what happens: listening, connected, closed ports), **letters together (`-zv`, `-lv`)**, **a range of ports with `-z`** (`nc -z HOST 20-30` writes the open ones). The help page and `--words` are in the standard layout (USAGE, ARGUMENTS, FLAGS, EXAMPLES).

## 0.1.3 (2026-12-15)
* **Added: a spinner while the name and the connection are waited for, and while `nc -l` waits for a connection** (library busy; a terminal only). **Fixed: an unknown name said "uncaught exception"; it says `the name X was not found` (exit 1).**

## 0.1.2 (2026-12-13)
* **Added: a wrong option** is marked with `^`, the word that was meant is named, the options are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.1.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.1.0
* **Added:** the first release: connect, listen (`-l`), port test (`-z`), silence limit (`-w`), names are looked up.
