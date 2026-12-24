# rg changelog

## Unreleased
* **Added: `rg completion bash|zsh`**: the script that completes the commands and flags of `rg` from `rg --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 10 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.3
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.1.2 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.1.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.1.0
* **Added:** the first release: search for text in the files of a folder; `-e`, `-w`, `-E`, `-l`, `-c`, `-C`, `-i`, `-s`, `-H`.
* **Fixed:** none.
