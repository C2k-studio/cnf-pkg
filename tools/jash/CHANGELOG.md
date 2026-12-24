# jash changelog

## Unreleased
* **Added: `jash completion bash|zsh`**: the script that completes the commands and flags of `jash` from `jash --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 8 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.4
* **Changed: the lines of `jash --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.3
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.1.2 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.1.1
* **Changed:** `jash edit` opens `fcode` (it was `coderin`) when `EDITOR` is not set.
* **Fixed:** none.

## 0.1.0
* The settings file of the programs of Jaric, `~/.jash` (`JASH_FILE` names another): first line `[#jash]`, then `[section]` and `key = value` lines. The command: `jash list [SECTION]`, `get SECTION.KEY`, `set SECTION.KEY VALUE`, `unset`, `edit`, `path`, `import` (takes in `$PREFIX/etc/config.local`, `theme.toml` and the `JSH_COLOR_*` of `~/.jshrc`), `reset` (keeps `.jash.old`).
