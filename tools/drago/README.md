# drago

A tool to look inside binary files, made here step by step (stage 0.2). It reads files and never runs them; the only command that writes is `patch`, and it never writes without `-o` or `-y`.

```
drago info FILE          kind, size, header (ELF, PE)
drago hex FILE [-s AT] [-n N]
drago sections FILE      ELF, PE
drago segments FILE      ELF
drago symbols FILE       ELF
drago strings FILE [-n MIN]
drago find FILE 7f454c46          hex bytes
drago find FILE s:text            text
drago patch FILE 0x10 "de ad be ef" -o copy     change bytes (a copy), or -y (FILE.bak keeps the old)
drago unhex dump.txt out.bin      the bytes of a hex text (also the text of drago hex)
drago disasm FILE [-n N] [-s AT] [--addr ADDR] [--raw]       the ARM64 instructions, one a line (address, machine word, text)
```

**`drago disasm`** decodes ARM64 (AArch64): `.text` of an ELF by default (or the first executable segment, for a stripped program such
as jexcmp's own output); `--raw` reads a flat file of instructions directly (no ELF header needed); `--addr 0x...` starts at a virtual
address instead of the file's beginning (into an ELF's own address space, or a byte offset with `--raw`); `-n` stops after that many
instructions. It is checked word for word against `jexcmp -mc` on a real compiled program, so it is not a guess at the encoding. x86-64 is
the next step; SIMD and floating point instructions print as `.word` (not decoded yet — `jx86`, whose decoding this follows, cannot run
them either).

Next stages (the plan): the x86-64 half of the disassembler, functions and the flow of a program (xref), a debugger on top of the emulator,
an interactive hex editor, and several panes (disasm, hex, registers, strings) in one window. For files you own or may study. License: MPL-2.0.

## Install
```
cnf install drago
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s drago     # with curl
```

## A short lesson
1. `drago info FILE` says what a file is.
2. `drago hex FILE -n 64` shows the first 64 bytes.
3. `drago strings FILE` shows the texts inside it.
4. `drago disasm FILE -n 20` shows the first 20 ARM64 instructions of a program.
