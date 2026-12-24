# files changelog

## Unreleased
* **Added: `files completion bash|zsh`**: the script that completes the commands and flags of `files` from `files --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 17 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.3
* **Changed: the lines of `files --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.2
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.1.1 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.1.0
* **New tool:** a few things cp/mv/rm (in jsh) do not.
  * `files ls` / `files du` — a listing with human-readable sizes (folders too, added up).
  * `files trash` / `files restore` / `files empty-trash` — delete by moving to `~/.trash` so it can be undone.
  * `files dup` — files in a folder that are exact copies of one another (by content, not by name).
