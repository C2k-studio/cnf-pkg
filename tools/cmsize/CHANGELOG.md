# Changelog

## Unreleased
* **Added: `cmsize completion bash|zsh`**: the script that completes the commands and flags of `cmsize` from `cmsize --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 2 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.3
* **Changed: the lines of `cmsize --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## Unreleased
* `<zipcore>` comes from Jcmp-libs (no local copy).

## 0.1.2
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.1.1 (2026-12-15)
* **Added: `cmsize --words`** (design 46: the commands, their operands and the flags, one on a line).

## 0.1.0 (2026-12-14)
* **Added: cmsize**, one tool for `zipj`, `unj`, `tarj` and `gzj` (they work under their old names for three releases) and the new file `.char` (compressed, a SHA-256 for every file and one at the end). `cmsize pack | open | list`.
