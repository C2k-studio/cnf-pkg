# Changelog

## Unreleased
* The first version (designed by the AI at the owner's order 2026-12-19, adjustable): a sampling profiler on ptrace. The program is stopped every `--every MS` (5), its program counter is looked up in the symbols (ELF `.symtab` / `.dynsym` of the program and of every shared library in `/proc/PID/maps`, or the `-xmap` label file of a jexcmp program), and the table shows percent, samples, a bar, function and module (`--top N`, `--json`, `--map FILE`). Function level only; no callers, no source lines; only the first process.
