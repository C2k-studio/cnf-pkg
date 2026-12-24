# Changelog

## Unreleased
* **Changed: the 20 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.9
* **Changed: the lines of `airn --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.8
* **Fixed: a program that waits for the app ends when the session dies** (the terminal is closed) instead of hanging (library exapi 0.1.5: a request to the app watches the terminal). `tools/_gh/check_ctrlc.py` checks Ctrl-C and a dead session on 16 commands: all end within 3 s and leave no process behind.

## 0.1.7
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.6
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.1.5 (2026-12-15)
* **Added: `airn --words`** (design 46: the commands, their operands and the flags, one on a line: `cmd`, `arg`, `flag`), so that the shell and the guess know the words of the tool.

## 0.1.4 (2026-12-15)
* **Added: a spinner while the first request waits** (library busy; a terminal only; nothing in a pipe; a load test draws none).

## 0.1.3 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.1.2 (2026-12-13)
* **Added: a wrong command** is marked with `^`, the word that was meant is named, the commands are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.1.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.1.0
* **Added:** the new tool for the work of the web: `airn get`, `post`, `serve`, `log`, `download` (they were commands of `mipo`, which only browses now).
