# fd: find files and folders by name

A short way to search. `fd report` shows every file and folder below this one whose name has `report` in it. One Jex program.

```
fd report            names with "report" (a word with a capital is searched as written)
fd -e pdf            only .pdf files
fd -e js src         .js files in the folder src
fd -t d config       only folders with "config" in the name (f: files, l: links)
fd '*.js'            a pattern with * or ? fits the whole name
fd . src             everything in src
```

| option | meaning |
|---|---|
| `-e END` | the ending of the file (may be given more than once) |
| `-t f` / `-t d` / `-t l` | files, folders or links |
| `-H` | hidden names (those that begin with a point) too |
| `-d N` | at most N folders deep |
| `-s` / `-i` | capitals count / do not count |

Folders are shown with a `/` at the end, blue on a terminal. Links are not entered, and `.git` never is. The exit code is 0 also when
nothing is found, and 2 for a wrong command. With one word after `-e` that is a folder, it is the folder to search.

`find` (a part of jbox) stays: `find . -name '*.pdf' -type f`.

## Install
```
cnf install fd
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s fd     # with curl
```

## A short lesson
1. Go to a folder with files and type `fd note`.
2. Only the text files: `fd -e txt`.
3. Only the folders: `fd -t d`.
4. In one folder: `fd -e md docs`.

## Build
```
sh build.sh            # JCMP=path chooses the compiler
sh test.sh
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
