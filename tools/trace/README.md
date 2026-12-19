# trace

Runs a program and shows every system call it makes, like `strace` (it uses `ptrace`, Linux ARM64).

```
trace ls /tmp                      every call:  openat(AT_FDCWD, "/tmp", O_RDONLY|O_DIRECTORY) = 3 <0.000041>
trace --filter file cat a.txt      only file calls (groups: file net proc mem signal time, or names: openat,read)
trace --summary make               only a table: calls, errors and time for each system call
trace --json cat a.txt             one JSON object per call
trace -o out.txt PROGRAM           write the trace to a file (the error output otherwise)
```

The program runs as usual and its exit code is the exit code of `trace`. Processes and threads that the program starts are followed; their lines start with `[pid N]`. The time of a call is measured at the stops of the tracer; the cost of a stop (measured when `trace` starts) is taken off, so the times are close to the real ones but not exact. `trace --help`, `trace --words`.

## Install
```
cnf install trace
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s trace     # with curl
```

## A short lesson
1. `trace true` shows what even an empty program asks the system for: it loads libraries (`openat`, `mmap`) before it ends (`exit_group`).
2. `trace --filter file cat a.txt` shows only the files: `openat` gives a number (a file descriptor), `read` and `write` use that number.
3. `trace --summary PROGRAM` says where the calls go: many `openat` with errors often mean a program looks for a file in many places.
4. A line ending in `= -1 ENOENT (...)` is a call that failed: the name after `-1` tells why.

License: MPL-2.0.
