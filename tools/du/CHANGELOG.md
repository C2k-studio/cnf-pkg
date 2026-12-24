# Changelog

## Unreleased
* **Added: `du completion bash|zsh`**: the script that completes the commands and flags of `du` from `du --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 9 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.2.0
* **Changed (the standard says so): `du` counts the room on the disk, like POSIX and GNU `du`** (`walk` reads `stat`: st_blocks x 512, the folder itself included; `stat_of`; before it added up the lengths of the files and left the folders out). Same numbers as the system `du` on a test tree (24 / 35 / 39 for a 25000-byte tree). A file with two names counts once (`counted_before`). `-b` / `--apparent-size` give the length (a folder counts its own length, as GNU does); `-k` (1K, the default), `-m`, `-c` (a total line), `-x` (one file system), `--max-depth=N`; an unreadable folder makes the exit code 1; the help lines are at most 38 columns. A link still counts nothing (no lstat in the library). Test: `test_du.py` (the expected numbers are read by Python with os.stat; the hard link part is skipped on Android, which refuses `ln`).

## 0.1.4
* **Changed: the lines of `du --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.3
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.1.2 (2026-12-13)
* **Added: a wrong option or command** is marked with `^`, the word that was meant is named, the valid words are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.1.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.1.0
* first release: sizes of folders (-h -s -d -a -t -b)
