# ar

Make and read .a archives in the GNU format (long names in the // table): `ar r|q|t|x|p|d ARCHIVE [FILE...]`, modifiers `c` `v`. Times and owners are written as 0 and the mode as 644, like `ar D`, so the bytes equal `ar rcD`.
Not done: the symbol table (`s`, for archives of objects), `ar m`, `a/b` positions, thin archives, BSD names.

Test: `sh test.sh` (GNU ar reads ours, ours reads GNU, the bytes equal ar rcD).

License: MPL-2.0.

## Install
```
cnf install ar
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s ar     # with curl
```

## A short lesson
1. `ar rc lib.a a.o b.o` makes an archive.
2. `ar t lib.a` lists the names.
3. `ar x lib.a a.o` takes one file out.
