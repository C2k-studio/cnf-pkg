# prof

Runs a program and shows which functions use the time: a sampling profiler (it looks at the program every 5 ms with `ptrace` and names the function it is in; Linux ARM64).

```
prof ./busy                           a table: percent, samples, a bar, the function and its module
prof --every 2 --top 10 python3 x.py  look every 2 ms, show 10 functions
prof --json ./busy                    the table as JSON
prof --map busy.map ./busy            the label file of a jexcmp program (jexcmp busy.jex -o busy -xmap busy.map; busy.map next to the program is found by itself)
```

Programs of the system and shared libraries have their names in the ELF file and need nothing more; a program of `jexcmp` needs the label file from `-xmap`. Function level only: no source lines, no callers yet. Only the first process is looked at. The table goes to the error output; the program's own output is not touched, and its exit code is the exit code of `prof`. `prof --help`, `prof --words`.

## Install
```
cnf install prof
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s prof     # with curl
```

## A short lesson
1. `prof ./program` runs it and then prints where the time went: the first line is the function that used most.
2. Make that function faster (or call it less often), run `prof` again, and see whether the bar got shorter.
3. A small program may run shorter than a few samples: use `--every 1`, or give it more work.
4. `[no symbols]` means the program has no names in it: for a jexcmp program add `-xmap`.

License: MPL-2.0.
