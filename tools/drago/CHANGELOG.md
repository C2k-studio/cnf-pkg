# drago changelog

## Unreleased
* **Added: `drago completion bash|zsh`**: the script that completes the commands and flags of `drago` from `drago --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 24 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.3.3
* **Changed: the lines of `drago --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.3.2
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.3.1 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.3.0
* **Added:** `drago disasm FILE [--arch arm64] [-s AT] [-n N] [--addr ADDR] [--raw]` — the ARM64 (AArch64) instructions of a program, one a line (address, the machine word, the text): `.text` of an ELF by default, the first executable segment when a file has no section headers (jexcmp's own output), or `--raw` to read a flat file of instructions directly. Checked word for word against what `jexcmp -mc` itself says its own output is, on a real compiled program. x86-64 is the next step; SIMD and floating point instructions are not decoded yet (shown as `.word` — `jx86`, the engine this reads the same instruction set as, cannot run them either).

## 0.2.0
* **Added:** `sections`, `segments` and `symbols` (ELF64; sections also for PE), `strings`, `find` (hex bytes or `s:text`), `patch` (changes bytes at an offset: `-o` writes a copy, `-y` changes the file and keeps the old as `FILE.bak`; it refuses to do either silently), `unhex` (the bytes of a hex text, also the output of `drago hex`).
* **Fixed:** `drago hex FILE` printed "hex needs a file" (the file word was never read), and printed an empty last line.

## 0.1.0
* **Added:** the first stage: hex dump and a guess of the kind of file (ELF, PE, JPEG, PNG, zip, script and others), the size, and basic ELF/PE header fields.
* **Fixed:** none.
