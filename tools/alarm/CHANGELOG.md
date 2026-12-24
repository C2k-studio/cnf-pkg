# Changelog

## Unreleased
* **Added: `alarm completion bash|zsh`**: the script that completes the commands and flags of `alarm` from `alarm --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 9 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.6
* **Changed: the lines of `alarm --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.5
* **Fixed: a program that waits for the app ends when the session dies** (the terminal is closed) instead of hanging (library exapi 0.1.5: a request to the app watches the terminal). `tools/_gh/check_ctrlc.py` checks Ctrl-C and a dead session on 16 commands: all end within 3 s and leave no process behind.

## 0.1.4
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.1.3
* **Changed: the tool uses the library `exapi` (`#import <exapi>`) instead of its own copy of exapi.j** (the copy clashed with the library once a library such as busy imports it).

## 0.1.2 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.1.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.1.0
* **Added:** the first release: `alarm TIME [message]` (10m, 1h30m, 90s, 07:30), `ls`, `cancel`; a notification and vibration in the app.
