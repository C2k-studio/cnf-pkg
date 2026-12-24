# zipj changelog

## 0.1.8
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.7
* **Added: `zipj completion bash|zsh`**: the script that completes the commands and flags of `zipj` from `zipj --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 7 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.6
* **Changed: the lines of `zipj --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.5
* **Added: `zipj --words`** (the words of the tool for the shell and the guess: `# zipj 0.1.5`, then `cmd` / `arg` / `flag` lines; docs/CLI-STANDARD.md section 11): it was the one of the 10 tools of the catalog that did not have it. The version is 0.1.5.

## Unreleased
* `<zipcore>` comes from Jcmp-libs (no local copy).

## 0.1.4 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.1.3
* **Changed:** the keyboard key by key (raw mode) is `Term::raw_on` / `raw_keys` / `raw_full` / `raw_off` of the library, not a copy of the termios code.
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.1.2
* **Fixed:** `unj FILE.tar.gz` (also `.tgz`, `.tar`) opens the whole archive in one step (it left a `.tar` and then said "is not a zip file"); the work is done by `tarj` (`ex install tarj`).

## 0.1.1
* **Fixed:** `zipj --help` (and `-h`) prints the usage of `zipj` and `unj` and exits 0 (it exited 2).

## 0.1.0
* zipj and unj: zip (deflate, store), a password (ZipCrypto, asked without an echo), -f, -o, -l, .gz.
