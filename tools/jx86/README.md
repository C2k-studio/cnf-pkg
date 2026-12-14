> **jx86 has moved to [simucli](https://github.com/C2k-studio/simu-cpu)** (`cnf install simucli`): the same x86-64 core and the same tests are in it now (`simu86 run | stats | trace | info PROG`), together with the ARM64 machine and the empty machine for an operating system. jx86 stays installable for a while.

# jx86

A **CPU simulator for Linux programs**, written in Jex: it runs a static program of x86-64 or arm64 (every Jex program on this phone is
arm64) one instruction at a time, and tells what it did. It is a user-mode emulator: it does not boot an operating system (yet).

## Start here
```
jx86 demo              # try it: a small program is built, run on the simulated CPU, and explained
jx86 stats my.jex      # build your program, run it, say what it did
jx86 my.jex            # build and run
```
`stats` shows how many instructions ran and what kind they were, for example:
```
  20.1 %       43207  compare  #####
  19.9 %       42902  branch (if)  ####
  12.6 %       27105  multiply  ###
```
Fewer instructions usually means a faster program: change the code and run `stats` again.
**Limits:** an arm64 program (every Jex program here) may not use `float` / `double` yet; x86-64 programs may.

**What it is for.** (1) To test the x86_64 backend of `jexcmp` (version 1.4) on the phone where it is written. (2) A tool that can *measure*: instruction counts now; later a trace, a simulated cache and an
estimate of cycles for a CPU model (step E5 of `design 29` in the compiler repository), which is what the tuning of 1.5 needs. (3) The CPU of an x86_64 Jaric OS.

## What it runs (steps E1: the integer core, E2: floating point)
Prefixes (66, F2, F3, segment FS, REX), the instructions that compilers use for integers: `mov lea add or adc sbb and sub xor cmp test inc dec neg not mul imul div idiv shl shr sar rol ror shld shrd
bt bts btr btc bsf bsr tzcnt lzcnt bswap cmpxchg xadd xchg movzx movsx movsxd cmovcc setcc jcc jmp call ret push pop leave cbw cwde cdqe cwd cdq cqo pushf popf` with the right flags, the string
instructions (`movs stos lods cmps scas` with `rep`), `cpuid` (a plain x86_64 with SSE2), and the Linux system calls `read write writev exit exit_group brk mmap` (anonymous) `munmap mprotect madvise
arch_prctl clock_gettime getpid gettid uname getrandom futex`. A program that uses something else stops with the address and the bytes of the instruction (`unknown instruction`).
Floating point (SSE, scalar and the packed forms the compiler needs) works since 0.2.0. SSE2 integer and float vector code works since 0.3.0. arm64 (the integer core) runs since 0.4.0, chosen by the file itself. Files work since 0.5.0. Not yet: threads (E4), a dynamic loader, AVX (E6).

## How it is tested
`sh test.sh` builds freestanding C programs for x86_64 with `clang` at -O0, -O1, -O2 and -Os (arithmetic of every size and sign, calls, structs, switch tables, function pointers, arrays, sorting,
bit tricks) and requires the same output and exit code from `jx86` and from `qemu-x86_64` (`pkg install qemu-user-x86-64` in Termux): 16 runs. Needs clang with lld, and qemu.

## Speed (honest)
A plain interpreter that decodes every instruction again: about 4.5 million instructions per second on this phone (fib(30), 27 million instructions, takes 6 s; qemu takes 0.2 s). Enough for tests
and counting; a decoded-block cache is the next step (target 30 to 100 million per second).

License: MPL-2.0.

## Commands
```
jx86 run PROGRAM [ARGS]     run it (jx86 PROGRAM is the same)
jx86 info PROGRAM           the CPU, the kind, and whether jx86 can run it
jx86 stats PROGRAM          run it and say the time, the speed and the instructions used most
jx86 trace PROGRAM [N]      the first N instructions
jx86 cpus                   what each CPU can do
```

## Install
```
cnf install jx86
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s jx86     # with curl
```

## A short lesson
1. Build one: `clang -static -no-pie -nostdlib prog.c -o prog`.
2. `jx86 info prog` says what it is.
3. `jx86 stats prog` runs it and shows the instructions used most.
