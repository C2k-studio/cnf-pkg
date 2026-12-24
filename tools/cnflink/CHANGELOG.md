# Changelog

## 0.4.5
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.4.4
* **Added: `cnflink completion bash|zsh`**: the script that completes the commands and flags of `cnflink` from `cnflink --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 1 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.4.3
* **Fixed: the first line of `cnflink --words` had no version** (it said `# cnflink`; the form of the other tools, docs/CLI-STANDARD.md section 11 and the test of each, is `# cnflink VERSION`): now `# cnflink 0.4.3`. Test in `test.sh`.

## 0.4.2
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.4.1 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.4.0 (2026-12-14, not released yet)
* **Changed: exlink is now cnflink** (the name of the tools of the package side; `ex` became `cnf`). The program, the help pages, the README and the tests say cnflink. The old name exlink stays as a forwarding entry for three releases after the release.

## 0.3.1 (2026-12-13)
* **Added: help like `gh`**: `cnflink help`, `cnflink help COMMAND` and `cnflink COMMAND --help` (the old flags -viw -snd ... give the same page); a wrong command is marked and the word that was meant is named, exit 2.
* **Changed:** the message when the app does not answer no longer speaks of Jaric.

## 0.3.0 (2026-12-06)
* **Changed: the tool is called `cnflink` now** (it links the terminal to the apps of the phone). The commands are the same; the old name `jearlink` stays as an alias for one release. The name `chardrop` is a new tool (sharing files between devices), not this one.

## 0.2.1
* **Changed:** the keyboard key by key (raw mode) is `Term::raw_on` / `raw_keys` / `raw_full` / `raw_off` of the library, not a copy of the termios code.
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.2.0
* **Added:** `jearlink -ins NAME.apk` (also `install`): the installer of the system opens over exshell for that file, so an app is installed without leaving the terminal and finding the file in another app. The first time Android asks to allow exshell to install apps: allow it and run the command again.
* **Changed:** `str(x)` is `stg(x)`.

## 0.1.1
* **Added:** `-viw FILE` opens a local file in the app that fits it.
* **Fixed:** `-sh Blonde.mp3` (a name next to you, a drive path or a path of the virtual root) said "there is no such file": the program now gives the app the real path of the file.

## 0.1.0
* **Added:** `view`, `send`, `share`, `pick`, `call`, `app`, `apps`, `notify`.
* **Fixed:** none (first version).
