# column

Put text in columns: `column -t` lines up the fields of every line (`-s SEP` split at SEP, `-o STR` between columns); `column` alone makes a list in columns that fit the screen. Thai marks count as no width. License: MPL-2.0.

## Install
```
cnf install column
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s column     # with curl
```

## A short lesson
1. Make a file with `printf 'a bb\nccc d\n' > t.txt`.
2. `column -t t.txt` lines up the fields.
3. `column -t -s , data.csv` splits at commas.
