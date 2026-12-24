# tarj changelog

## 0.1.7
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.6
* **Added: `tarj completion bash|zsh`**: the script that completes the commands and flags of `tarj` from `tarj --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 23 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.5
* **Changed: the lines of `tarj --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.4
* **Added: `tarj --words`** (the words of the tool for the shell and the guess: `# tarj 0.1.4`, then `cmd` / `arg` / `flag` lines; docs/CLI-STANDARD.md section 11): it was the one of the 10 tools of the catalog that did not have it. The version is 0.1.4.

## 0.1.3 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.1.2
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.1.1
* **Fixed:** `tarj --help` (and `-h`) prints the usage and exits 0 (it printed it and exited 2).

## 0.1.0
* tarj (c, x, t) and gzj: tar (ustar, long names, GNU and pax names read), .tar.gz / .tgz, gzip files. Uses the library deflate.
