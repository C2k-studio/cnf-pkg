# cmsh: the shell of Chemora OS (the new name of jsh)

The command shell of Chemora OS (`cmsh` = command shell, the shell of the terminal `cmf`). It replaces `jsh` (the owner's decision of 2026-12-14: the shell is written again, all of it).

**The language and the code are those of [jsh](../jsh/README.md)** (the owner, 2026-12-14: no new language; cmsh is jsh renamed, put in order, with fewer bugs and a better use), so every script of `jsh` runs. What is new:
* the name `cmsh` (`SHELL=cmsh`, the messages);
* a script begins with the line `#!cmsh` and ends in `.cm` (a script that ends in `.jsh` or begins with `#!jsh` still runs, for three releases);
* the drive `h:` is home (`f:` is the old name, kept for three releases); the names `h s r c t l p d n v` and the digits are reserved: `drive new` refuses them (design 44).

* the files of a person: `~/.cmshrc`, `~/.cmsh_history`, `~/.cmsh_drives`, `~/.cmsh_quiet`; the colours `CMSH_COLOR_NAME / PATH / MARK / ERROR`. The old `~/.jsh*` files and `JSH_COLOR_*` are still read while the new ones do not exist (three releases);
* the prompt says `h:` for home; `CMSH_HINT_FILE` is set beside `JSH_HINT_FILE` (the same file: `ex` still writes into the old name);
* the cover shows the logo CMF and the facts of the machine.

**Not done yet:** the page `cmsh help` in the full form of `docs/CLI-STANDARD.md` 2.1 (the first page is `help/cmsh.txt`), of the old list of jsh bugs, `${x%.y}`, `${x#p}`, `${#x}`, `${x:1:3}` and a quoted `;` work (checked and locked by tests on 2026-12-24); **arrays** (`a=(1 2 3)`, `${a[1]}`) and `fg` / `bg` are still open; the app `cmf` starting `cmsh` instead of `jsh`.

Build and test: `sh build.sh`, `sh test.sh` (`JCMP=path` chooses the compiler). Licence: Mozilla Public License 2.0, as jsh.

## The guess of a folder and of a word (0.1.4)
`cd` to a folder that is not there says which one was meant and offers it at the next prompt (Tab takes it): typos, a half-typed name, the wrong case, each part of a path. A command that is not found is guessed too (and `cnf install NAME` is offered when cnf lists the tool). The scoring is the same as in cnf; the plan to read the words of every tool (`TOOL --words`): docs/design/46-command-words.md of the compiler repository.

## The Tab key (0.1.4)
Tab takes the best guess (the grey text). A second Tab opens a menu of the other names on the same row: Tab / Right / Down go on, Left / Up go back, Enter takes the lit one (the line is not run), Esc gives back what you typed. The order is by what you typed most (the last 3000 lines of ~/.cmsh_history), then by name. Drive paths (`0:/Down`, `h:/pro`) are guessed too. Test: `tab_test.py` (a pty).

## cmf: the settings of the app (0.2.0)
`cmf set theme black`, `cmf get font`, `cmf list` (every key and what it can be), `cmf settings` (the screen), `cmf file`, `cmf reload`, `cmf check`. It was `cnf setting ...`; cnf keeps its words for three releases and names `cmf`. Only inside the app cmf the words do something (the app listens for them).

## Install
```
cnf install cmsh
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s cmsh     # with curl
```

## A short lesson
1. `cmsh --help` shows every word of the tool.
2. `cmsh --version` prints the version.
3. `cmsh --words` lists the words for completion.
