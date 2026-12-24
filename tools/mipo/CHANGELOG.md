# mipo changelog

## Unreleased
* **Added: `mipo completion bash|zsh`**: the script that completes the commands and flags of `mipo` from `mipo --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 18 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.4.5
* **Changed: the lines of `mipo --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.4.4
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.4.3 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.4.2 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.4.1
* **Changed:** the keyboard key by key (raw mode) is `Term::raw_on` / `raw_keys` / `raw_full` / `raw_off` of the library, not a copy of the termios code.
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.4.0
* **Changed:** mipo only browses the web now: `open`, `log` (of the window), `forget`. `get`, `post`, `serve`, `download` moved to `airn`; `inspect`, `scan` (now `airc site`), `dns`, `tcp`, `ip`, `route`, `ssh`, `scp` moved to `airc`. The old words say where they went.

## 0.3.0
* **Added:** the log: `--log FILE` (or `MIPO_LOG=FILE`) writes a line of JSON for each request (time, method, address, status, bytes, milliseconds, error); `mipo log [-n N]` reads it, `mipo log clear` empties it; `-v` says the requests on the screen. `mipo open ADDRESS -v --log FILE` also catches every request the page itself makes (scripts, pictures, calls) and its console. Off unless asked for.
* **Added:** `mipo open FILE` (a file or a folder): it is served on this device while the window is open and its address is opened (`mipo open quiz.html`).
* **Fixed:** an address that the web window does not take ends `mipo open` at once (it did not, and its `close` was answered into the shell: `jsh: 7777: command not found`).

## 0.2.0
* **Added:** `forget` (the web window forgets the logins and the data of the sites; the app keeps a login between the openings).
* **Added:** `download` (jurl), `ip` and `route` (ifconfig, route of jbox), `ssh` and `scp` (dropbear): mipo hands over to the tools, the words go as they are.

## 0.1.0
* **Added:** the first version: `open` (the web window of exshell), `get`, `post`, `inspect`, `scan`, `serve` (the tool serve is folded into it; words in any order: `mipo learn.html 127.0.0.1 8080`), and `dns`, `ports`, `tcp` that hand over to dig, netscan and nc. It takes the place of jrawser, serve and the first `web`.
