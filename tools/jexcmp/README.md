# jexcmp

The Jex compiler with its standard library (the folder `Library`; a compiler and its library are a pair). `cnf install jexcmp` also brings the
command `jex` (libraries). Source and releases of the compiler: <https://github.com/C2k-studio/Jexcmp>. (`jexcmp` was its old name.)

## Install
```
cnf install jexcmp
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s jexcmp     # with curl
```

## A short lesson
1. `cnf install jexcmp` installs it (the commands `jexcmp` and `jexc` are the same program).
2. Save `fnv main() { jout << "hi\n"; }` as `hi.jex`.
3. `jexcmp hi.jex -o hi && ./hi` prints hi.

## Commands
| command | what it does |
|---|---|
| `jexcmp file.jex -o prog` | build a program |
| `jexcmp file.jex -d -o prog` | build with checks: array bounds, memory that is never freed |
| `jexcmp file.jex -l -o lib.so` | a shared library (`export` marks the entry points) |
| `jexcmp file.jex -target arm32 -o prog` | a program for 32-bit ARM |
| `jexcmp file.jex -show NAME` | the machine code of one function |
| `jexcmp -help` / `-version` | all options / the version |
| `jex install NAME` / `jex list` | fetch a library / see all of them |

**License:** Mozilla Public License 2.0.
