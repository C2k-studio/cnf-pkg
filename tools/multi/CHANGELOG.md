# Changelog

## Unreleased
* **Added: `multi completion bash|zsh`**: the script that completes the commands and flags of `multi` from `multi --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 27 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.6
* **Changed: the lines of `multi --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.5
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.1.4 (2026-12-13)
* **Added: a wrong command** is marked with `^`, the word that was meant is named, the commands are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.1.3
* **Changed:** the keyboard key by key (raw mode) is `Term::raw_on` / `raw_keys` / `raw_full` / `raw_off` of the library, not a copy of the termios code.
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.1.2
* **Changed:** the addresses of the repository are `C2k-studio` now (the organisation was renamed); the old ones still lead to the same place.

## 0.1.1
* **Added:** `--help` ends with examples.
## 0.1.0
* **Added:** the first release: sessions that stay alive in the background (`new`, `ls`, `attach`, `send`, `log`, `kill`), Ctrl-B d to leave, one window per session.
