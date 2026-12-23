# glibc-run

Runs a program built for glibc Linux (for example `claude`, which npm installs as a glibc ELF) on Android, through the loader of the package `glibc` of cnf. For: a person who gets "this file is not a program that this phone can run" for such a program. Assumes `cnf install glibc`.

```
cnf install glibc
glibc-run claude --version
glibc-run --dir /other/glibc claude
```
It starts `LOADER --library-path LIB PROGRAM ARGS...` and gives back the exit code of the program. The shell `cmsh` does the same by itself when you type the name of such a program (and says once `(running through the glibc loader of cnf)`).
**Not done:** `libstdc++` and other libraries are not in the package glibc (it has the loader, libc, libm, libdl, libpthread, librt, libresolv, libgcc_s: 4.8 MB); a program that needs more says which library is missing.

## Install
```
cnf install glibc-run
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s glibc-run     # with curl
```

## A short lesson
1. `glibc-run --help` shows the words.
2. `glibc-run PROGRAM --version` starts a glibc program through the loader.
3. A wrong word or a missing package says what to do (`cnf install glibc`).

Test: `sh test.sh` (a fake loader, a shell script, stands for the glibc loader). License: MPL-2.0.
