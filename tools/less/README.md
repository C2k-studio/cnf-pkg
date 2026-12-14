# less: read a long text page by page

```
less FILE                    open a file (more files: :n the next, :p the one before)
COMMAND | less               read what a command says:  ls -l | less     history | less
less -N FILE                 with line numbers (# turns them on and off in the program)
less -R FILE                 keep the colours of the text (without it the colour codes are left out)
```
It opens on a screen of its own and the screen you had comes back when you leave (`q`).

## Commands
| Key | What it does |
|---|---|
| `Space`, `f`, `PageDown` | the next page |
| `b`, `PageUp` | the page before |
| `Down`, `j`, `Enter`, `e` / `Up`, `k`, `y` | one line down / up |
| `d` / `u` | half a page down / up |
| `g`, `Home` / `G`, `End` | the top / the end |
| `Left` / `Right` | sideways: a line wider than the screen is cut, these show the rest |
| `/text` + Enter, `?text` + Enter | search down / up; a text with only small letters finds any case; the places are shown in reverse colours; `Esc` cancels |
| `n` / `m` | the next place / the one before |
| `#` | line numbers on / off |
| `:n`, `:p` | the next / the one before file |
| `h` | the keys |
| `q` | leave |

Without a terminal (the output goes to a file or a pipe) `less` only copies the text, like `cat`. A binary file is refused. The whole file is read at the start.

## Install
```
cnf install less
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s less     # with curl 
```
Both check the SHA-256 of the file before anything is installed. Update later with the same command.

## A short lesson
1. `less README.md`: Space goes on, `b` goes back, `q` leaves.
2. `/install` then Enter finds the word `install`; `n` goes to the next place.
3. `ls -l /usr/bin | less`: a long answer, page by page.

## Build
```
sh build.sh            # JCMP=path chooses the compiler
sh test.sh             # needs python3 for the screen test
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
