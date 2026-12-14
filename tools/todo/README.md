# todo: a list of things to do

```
todo                  what is open
todo add buy milk     one more
todo done 1 3         done (the numbers of the list)
todo undo 1           open again
todo rm 2             take it out
todo all | find WORD | clear
```
The list is the plain text file `~/.todo.txt` (`TODO_FILE` names another), a line each: `[ ] words` or `[x] words`; you can edit it by hand.

## Install
```
cnf install todo
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s todo     # with curl 
```
Both check the SHA-256 of the file before anything is installed. Update later with the same command.

## A short lesson
1. `todo add read one page`.
2. `todo` shows it with its number.
3. `todo done 1`, later `todo clear`.

## Build
```
sh build.sh            # JCMP=path chooses the compiler
sh test.sh
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
