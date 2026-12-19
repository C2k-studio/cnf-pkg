# Changelog

## Unreleased
* The first version (designed by the AI at the owner's order 2026-12-19, adjustable): every system call with its arguments decoded (paths, flags, buffers), the result and the time; `--summary`, `--filter` (names or groups), `--json`, `-o FILE`; the exit code of the program is the exit code of `trace`; the program is killed when `trace` is. Children are not followed yet; no source lines (the compiler writes no debug info yet).
