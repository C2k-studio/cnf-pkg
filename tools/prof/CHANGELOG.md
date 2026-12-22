# Changelog

## 0.1.1
* **Changed: the lines of `prof --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## Unreleased
* `--lines FILE` (and `PROGRAM.lines` next to the program): the rows are source lines `file:line  function`, from the table that jexcmp writes with `-xlines` (needs a jexcmp that has `-xlines`; a program of jexcmp only, ARM64).

## 0.1.0
* The first version (designed by the AI at the owner's order 2026-12-19, adjustable): a sampling profiler on ptrace. The program is stopped every `--every MS` (5), its program counter is looked up in the symbols (ELF `.symtab` / `.dynsym` of the program and of every shared library in `/proc/PID/maps`, or the `-xmap` label file of a jexcmp program), and the table shows percent, samples, a bar, function and module (`--top N`, `--json`, `--map FILE`). Function level only; no callers, no source lines; only the first process.
