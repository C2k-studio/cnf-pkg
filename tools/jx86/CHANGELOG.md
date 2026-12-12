# Changelog

## 0.7.3 (2026-12-13)
* **Added: a wrong option** is marked with `^`, the word that was meant is named, the options are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.7.2
* **Changed:** the help says that jx86 has moved to simu86 (the x86-64 core is in `simu86 run | stats | trace | info`).

## 0.7.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.7.0
* **Added:** `jx86 my.jex` builds a Jex source and runs it; `jx86 demo` shows what the tool does without any file.
* **Changed:** `jx86 stats` says in words what the program did (read memory, compare, branch, divide ...) with shares and bars, not opcode numbers (`--count` still prints the numbers). The help is short and starts with three things to try; it fits a phone screen.
* **Fixed:** programs of jexcmp printed `the system call 100132 is not implemented`; floating point in an arm64 program now says clearly that it cannot be run yet.

## 0.6.0
* **Added:** a command line with commands: `jx86 run PROGRAM`, `info PROGRAM` (what it is and whether jx86 can run it), `stats PROGRAM` (the time, the speed, the instructions it used most), `trace PROGRAM [N]` (the first instructions), `cpus`, `help`, `version`. `jx86 PROGRAM` and the options of 0.5 still work.

## 0.5.0
* **Added:** easier to use: `--help` (what it is, how to make a program it can run), `--time` (time and speed), `--no-env`, clear messages (a dynamic program says what to do, a missing file, a 32 bit program, a full phone); the program now sees the environment variables of this machine; files work: `open`/`openat`, `close`, `lseek`, `pread`, `fstat`/`newfstatat` (the layout of the guest), `getcwd`, `readlinkat`, `gettimeofday`, `nanosleep`, for x86-64 and arm64 programs; `uname` tells aarch64 for an arm64 program. A test of the files (`tests/f1_files.c`) compared with qemu (x86-64) and with a native run (arm64).

## 0.4.0
* **Added:** arm64 (step A1 of the plan for more CPUs, in the same program: the machine of the ELF file tells which one runs): the integer core of AArch64 (data processing with immediates and registers, bitfields, multiply and divide, conditional select and compare, all the loads and stores with their addressing modes, pairs, exclusive and atomic accesses, branches, `svc`, the system registers a program needs). 5 programs at five optimisation levels and a test of 377 instruction forms with 61178 results are compared with a native run (or qemu-aarch64). No floating point or SIMD for arm64 yet (the next step, A2: build tests with -mgeneral-regs-only).

## 0.3.0
* **Added:** the integer SSE2 (step E3 of design 29): add, subtract, compare, multiply, min, max, saturated and average on lanes of 8, 16, 32 and 64 bits; shifts (by a count, an immediate, whole bytes); shuffles (`pshufd`, `pshuflw`, `pshufhw`, `shufps`, `shufpd`), unpack and pack, `pmovmskb`, `movmskps/pd`, `psadbw`, `pmaddwd`, packed conversions between integers, single and double, `cmpps/pd/ss/sd`, fences and `ldmxcsr/stmxcsr`; 35 tests at five optimisation levels (-O3 added) against `qemu-x86_64`, one with every instruction written by hand (intrinsics).

## 0.2.0
* **Added:** floating point (step E2 of design 29): the SSE/SSE2 registers xmm0-15, scalar and packed single and double arithmetic (add sub mul div sqrt min max), conversions to and from integers and between single and double, comparisons (`ucomis`/`comis`, also with NaN), moves (`movss movsd movaps movups movdqa movd movq movlps movhps`), `and/andn/or/xor` and `pxor`, `unpcklps/pd`; a test of 4 optimisation levels against `qemu-x86_64`.
* **Fixed:** the tests found no `libffi` for clang on a phone: `test.sh` now gives clang the library folder of Termux.

## 0.1.0
* **Added:** first release (step E1 of design 29): the loader of static x86_64 ELF programs, the integer core with flags, the string instructions, `cpuid`, the common Linux system calls, `--count` and `--limit`; 16 tests against `qemu-x86_64`.
* **Fixed:** none.
