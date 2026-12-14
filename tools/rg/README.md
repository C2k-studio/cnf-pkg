# rg: search for text in your code

`rg total` shows every line with `total` in the files of this folder and below, with the name of the file and the number of the line. One Jex program.

```
rg total                  every line with it ("total" also finds Total; a word with a capital is searched as written)
rg total src              only below src (files may be named too)
rg -e jex total           only .jex files
rg -w total               whole words only (not subtotal)
rg -C 2 "int main"        with two lines around
rg -E 'add[0-9]+'         a regular expression
rg -l total               only the names of the files
rg -c total               how many lines in each file
rg -- -x                  search for a text that begins with a dash
```

| option | meaning |
|---|---|
| `-e END` | the ending of the files (may be given more than once) |
| `-w` | whole words |
| `-E` | the word is a regular expression |
| `-l` / `-c` | the names of the files / the number of lines |
| `-C N` | N lines before and after |
| `-i` / `-s` | capitals do not count / count |
| `-H` | hidden files and folders too |

Files that are not text (they hold a zero byte), links, hidden names and `.git` are passed over. A very long line is shown around the
word. On a terminal the file, the line numbers and the word are coloured. Exit code: 0 found, 1 nothing, 2 a wrong command.
To find files by their **name** use [fd](../fd/README.md).

## Install
```
cnf install rg
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s rg     # with curl
```

## A short lesson
1. Go to a folder with code and type `rg main`.
2. Only one kind of file: `rg -e jex main`.
3. See the lines around: `rg -C 3 "int main"`.
4. Only which files: `rg -l main`.

## Build
```
sh build.sh            # JCMP=path chooses the compiler
sh test.sh
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
