# Changelog

## Unreleased
* **Changed: the 58 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.6.6
* **Changed: the lines of `task --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.6.5
* **task service [NAME] [--all] [--json]**: the programs that run on their own (their parent is init: started with & or nohup, nginx, sshd, a server): name, pid, how many sockets, memory, how long, the command; `NAME` shows the ones with this word in the name or command, in full; `--all` adds every program that holds a socket. Android closes /proc/net to a shell, so the ports are shown only where it is open; the run time needs the app cmf (`?` without it). The owner asked for the pending things on 2026-12-19; design A (our own services).

## 0.6.4
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.6.3
* **Added: the first two groups of the phone itself** (owner's wish list 2026-12-19): `task mem` (memory used / total with a bar, free, cache, swap; `--json`) and `task cpu` (the cores awake and the speed of each; `--json`). Android hides /proc/stat, /proc/uptime, the battery and the thermal files from a shell, so the four others ask the app cmf (the new verb `sysinfo`, library exapi 0.1.6, cmf 0.1.199.212): `task power` (battery bar, charging, health, heat, voltage), `task thermal`, `task uptime` (run time and awake time), `task disk` (used / total of the app data and the shared storage); all with `--json`. Outside the app they say so and exit 1. Test: test_app.py with a fake app.

## 0.6.2
* **Added: the live screen draws the panel of the chosen program** (design 51): its name, the cpu now, the memory, and a chart of three lines of its own cpu over the last looks (a screen of 24 rows or more). The chart moves with the chosen row.

## 0.6.1
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.6.0 (2026-12-15)
* **Changed: `top` is now `task`** (design 51: the manager of running programs with charts). The commands and the flags are the same (`task list`, `watch`, `info`, `kill`, the screen of its own). The program is also released as `top` for three releases: started as `top` it says `top X.Y.Z` for `--version`; the pages say `task`.

## 0.5.0 (2026-12-15)
* **Added: charts in the head** (library `viz`, design 51): the cpu and the memory have a gauge (green, yellow, red on the screen of its own) and a sparkline of the last 40 looks; swap is on the memory line. The head is three lines now.

## 0.4.0 (2026-12-14, not released yet)
**A redesign (docs/design/48-top-commands.md, designed with the owner).**
* **Added: commands** `top list`, `top watch`, `top info PID`, `top kill PID...`, `top help [COMMAND]`; flags with long words: `-s/--sort` (cpu mem pid time name threads) `-r` `-f/--filter` `-u/--user` `-n/--count` `-i/--interval` `-b/--busy` `-t/--tree` (depth first) `--bfs` `-l/--links` `-w/--wide` `--json` `-q` `-y`; `top --words` (design 46).
* **Changed: readable names** (the program first, wrappers show what they start, a long name loses its middle), a layout for a narrow screen, a head of two aligned lines.
* **Fixed: the cpu was 0.0 for every program in the first list** (the span was read from /proc/uptime, which is not readable on this Android: a span of 0); the clock of the program is used now. A new line in a long argument no longer breaks a row.
* **Changed:** `top -n 1` is `top list`, `top -d N` is `top -i N` (the old forms work and name the new one for three releases). New keys: `T` `B` `l` `b` `w` `i` `n` `h` and space.

## 0.3.0 (2026-12-13)
* **Changed:** the list has the columns of the Android `top` (PID USER PR NI VIRT RES SHR S %CPU %MEM TIME+ ARGS) under a summary (Tasks, Mem, Swap, CPU); sizes are short words (632K, 2.9M, 1.6G); the new screen keeps the arrows, sort keys, find and end.

## 0.2.1 (2026-12-13)
* **Added: a wrong option** is marked with `^`, the word that was meant is named, the options are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.2.0
* **Changed:** the keyboard key by key (raw mode) is `Term::raw_on` / `raw_keys` / `raw_full` / `raw_off` of the library, not a copy of the termios code.
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Added:** keys in the live screen: Up / Down (and PageUp, PageDown, Home, End) choose a program, `/` finds programs by a part of the name (Enter keeps the filter, Esc clears it), `k` ends the chosen program after a question (`y` / `n`).

## 0.1.0
* **Added:** the first release: a live list of programs on a screen of its own (it does not wipe what was on the screen), `-n 1`, `-d`.
