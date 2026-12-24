# drive changelog

## Unreleased
* **Added: `drive completion bash|zsh`**: the script that completes the commands and flags of `drive` from `drive --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 19 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.4.4
* **Changed: the lines of `drive --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.4.3 (2026-12-15)
* **Added: `drive --words`** (design 46: the commands, their operands and the flags, one on a line).

## 0.4.2 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.4.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.4.0
* **Added:** `drive -all` shows every entry of the files of the app, the folder that holds home (`usr`, `home`, hidden ones such as `.local`), then `usr` one level down and the number of commands in `usr/bin`, then home with its hidden files. It shows what `:/` alone does not reach.

## 0.3.1
* **Fixed:** `drive -help` was read as the name of a drive ("no drive -help"); `-help` now shows the help like `--help` and `-h`, and an unknown option says so and exits with 2.

## 0.3.0
* **Added:** `drive -p PATH` (also `-path`, `-part`) prints the real path of a path with a drive (`drive -p :/bin`, `drive -p 0:/Music`, `drive -p work:/a`); `drive -d REALPATH` prints the path with the drive (`/data/.../home/bin` gives `:/bin`).

## 0.2.0
* **Added:** sizes. `drive new NAME 2G` (or `NAME PATH 500M`) gives a drive a limit; `drive size NAME 1.5G|none` changes it; `drive NAME` shows used / limit and the percent; the list shows the limit; `drive check` lists the drives with a limit and exits with the number that are over. Units K, M, G, T (1024-based, decimals allowed). The limit is shown and checked, not enforced by the system yet (a plain folder cannot be stopped from growing; the Jaric kernel / VM will).

## 0.1.0
* **Added:** the tool `drive`: `drive` (the list), `drive NAME` (where a drive is and how many entries it holds), `drive new NAME` (a new drive with a new folder in `~/drives/NAME`), `drive new NAME PATH` (a drive of a folder that is there), `drive remove NAME [-d]` (take a drive away; `-d` also deletes its folder, only if `drive new` made it). It keeps the list in `~/.jsh_drives`, the file jsh reads, so a new drive is seen at once in the prompt and in paths (`NAME:/file`).
