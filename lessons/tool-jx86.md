# Tool: jx86 (run a program of another CPU)

**What it is:** a small computer made of software. Your phone has an ARM64 CPU. A program made for an x86-64 CPU (a PC) cannot run on it. `jx86` reads the x86-64 instructions one by one and does what the CPU would do. It also runs ARM64 programs and can count and show instructions, so it is a way to *learn how a CPU works*.

## What it can do
| Command | Meaning |
|---|---|
| `jx86 info PROGRAM` | what the file is (CPU, size) and can jx86 run it |
| `jx86 run PROGRAM` | run it (`jx86 PROGRAM` is the same) |
| `jx86 stats PROGRAM` | run it, then say the time and which instructions it used most |
| `jx86 trace PROGRAM 20` | show the first 20 instructions: address and code |
| `jx86 cpus` | the CPUs it knows |

It runs *static* programs (no shared libraries). Files, input/output, the clock and memory work; threads and sockets do not (yet).

## Try it (a program of 5 lines)
Make `hello.c` (the words `syscall` ask the system: 1 = write, 60 = exit):
```
void _start(void) {
    const char msg[] = "hello from x86\n";
    long r;
    __asm__ volatile("syscall" : "=a"(r) : "a"(1), "D"(1), "S"(msg), "d"(sizeof(msg) - 1) : "rcx", "r11", "memory");
    __asm__ volatile("syscall" : : "a"(60), "D"(7) : "rcx", "r11");
}
```
Build for x86-64 (needs the `clang` package: `cnf install clang`):
`clang --target=x86_64-linux-gnu -static -nostdlib -O1 hello.c -o hello`
Then: `jx86 info hello`, `jx86 run hello` (prints the text; the exit code is 7), `jx86 trace hello 4` (the first instructions), `jx86 stats hello` (10 instructions in all).

## What to learn from it
1. A program is only numbers. `trace` shows how the numbers become instructions (`mov`, `syscall`).
2. Print is not magic: it is the instruction `syscall` with 1 in a register.
3. Speed: `stats` shows which instructions cost most; a game loop is the same idea, many times a second.

## Try
1. Change the text and the exit code 7 to 42; build and run; check `echo $?`.
2. Make the text longer. How many instructions does `stats` say now?
3. Why is the number of instructions small for hello and large for a loop that counts to a million? (answer in `code-01-loop.md`)
