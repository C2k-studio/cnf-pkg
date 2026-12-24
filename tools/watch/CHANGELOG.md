# Changelog

## Unreleased
* **Added: `watch completion bash|zsh`**: the script that completes the commands and flags of `watch` from `watch --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 6 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.3
* **Changed: the lines of `watch --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.2
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.1.1 (2026-12-13)
* **Added: a wrong option** is marked with `^`, the word that was meant is named, the options are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.1.0
* **Added:** the first version: a command run again and again on a screen of its own (`-n` seconds, `-t` no title, `-c` count, `-e` stop when the answer does not change), a word with a pipe is run by jsh, q / Esc leave, Space runs it now.
