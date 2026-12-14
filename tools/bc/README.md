# bc

A calculator language for the command line: `echo "2^10" | bc`, `bc FILE`, `bc` for lines from the keyboard.

Operators `+ - * / % ^ ( )`, names (`a=5`), `scale=N` (digits after the point for `/`), `sqrt(x)`, with `-l` also `s c a l e` (sin, cos, atan, ln, exp) and scale 20. `quit` leaves.

Numbers are doubles (about 15 digits), not the endless digits of the real bc. License: MPL-2.0.

## Install
```
cnf install bc
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s bc     # with curl
```

## A short lesson
1. `echo "2^10" | bc` prints 1024.
2. `echo "scale=3; 10/3" | bc` prints 3.333.
3. `bc -l` adds sin, cos, atan, ln and exp.
