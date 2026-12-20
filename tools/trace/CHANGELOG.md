# Changelog

## Unreleased
* Starts faster: the tables of names are built only when a program is traced (`--version` 2.2 ms -> 1.5 ms, measured side by side, 400 runs each).

## 0.1.0
* The first version (designed by the AI at the owner's order 2026-12-19, adjustable): every system call with its arguments decoded (paths, flags, buffers), the result and the time; `--summary`, `--filter` (names or groups), `--json`, `-o FILE`; the exit code of the program is the exit code of `trace`; the program is killed when `trace` is. Processes and threads (fork, vfork, clone) are followed, lines get `[pid N]`; the cost of a ptrace stop is measured at the start and taken off each time; no source lines (the compiler writes no debug info yet).
