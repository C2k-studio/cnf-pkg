# Changelog

## Unreleased
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.1.2 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.1.1 (2026-12-13)
* **Added: a wrong option** is marked with `^`, the word that was meant is named, the options are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.1.0
* **Added:** the first version: `at TIME COMMAND` (`+10m` or `HH:MM`), `-l` list, `-c` output, `-d` cancel, `--clear`; the clock of the region from `UTC_OFFSET` or `~/.config/exshell/utc_offset`.
