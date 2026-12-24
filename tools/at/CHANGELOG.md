# Changelog

## Unreleased
* **Added: `at completion bash|zsh`**: the script that completes the commands and flags of `at` from `at --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 7 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.4
* **Changed: the lines of `at --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.3
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.1.2 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.1.1 (2026-12-13)
* **Added: a wrong option** is marked with `^`, the word that was meant is named, the options are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.1.0
* **Added:** the first version: `at TIME COMMAND` (`+10m` or `HH:MM`), `-l` list, `-c` output, `-d` cancel, `--clear`; the clock of the region from `UTC_OFFSET` or `~/.config/exshell/utc_offset`.
