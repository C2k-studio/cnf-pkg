# Changelog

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
