# split

Cut a file into pieces: `split -l N FILE [PREFIX]` (N lines each) or `split -b N FILE` (N bytes; k and m units). The pieces are PREFIXaa, PREFIXab ... (PREFIX is x). `-` is the standard input. License: MPL-2.0.

## Install
```
cnf install split
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s split     # with curl
```

## A short lesson
1. `split -l 1000 big.txt` makes pieces of 1000 lines: xaa, xab ...
2. `split -b 1m big.bin part_` makes pieces of one megabyte.
3. `cat part_* > again.bin` puts them together.
