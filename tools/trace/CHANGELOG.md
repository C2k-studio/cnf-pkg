# Changelog

## 0.1.5
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.4
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.3
* **Changed: the 3 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.2
* **Changed: the lines of `trace --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.1
* Starts faster: the tables of names are built only when a program is traced (`--version` 2.2 ms -> 1.5 ms, measured side by side, 400 runs each).

## 0.1.0
* The first version (designed by the AI at the owner's order 2026-12-19, adjustable): every system call with its arguments decoded (paths, flags, buffers), the result and the time; `--summary`, `--filter` (names or groups), `--json`, `-o FILE`; the exit code of the program is the exit code of `trace`; the program is killed when `trace` is. Processes and threads (fork, vfork, clone) are followed, lines get `[pid N]`; the cost of a ptrace stop is measured at the start and taken off each time; no source lines (the compiler writes no debug info yet).
