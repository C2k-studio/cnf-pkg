# Changelog

## 0.1.4 (2026-12-14)
* **Added: the guess of a folder.** `cd` to a name that is not there says which folder was meant (`did you mean Documents?`) and offers `cd Documents` at the next prompt (Tab takes it): a typo, a half-typed name, the wrong case, and each part of a path by itself. The same scoring as cnf (two letters swapped is one change, a key next to the right one is half, a name that starts like the word comes first).
* **Changed:** the package tool is `cnf` everywhere (the list of its words for Tab, `cnf restart`, the alias `upgrade`); the command `ex` is gone.

## 0.1.3 (not released yet)
* **Added:** a command that is not found but is in the list of tools of cnf (`.tools.look`, kept by cnf next to cmsh) gets the hint `(cnf install NAME)`, and Tab takes it. The older hints say `cnf install` too.

## 0.1.2 (2026-12-14)
* **Changed:** the name at the start of the prompt is `cnf` (the manager; it was `ex`): `cnf h:/>`. The tips name `cnf` instead of `ex`.

## 0.1.1 (2026-12-14)
* **Changed:** the cover shows only the logo, the facts of the machine and one line: `upgrade` and `help`, then the tip (the list of Start here is gone).
* **Added:** the alias `upgrade` (= `ex upgrade`).

## 0.1.0 (2026-12-14)
* **Changed: the files and the names of jsh become the names of cmsh.** `~/.cmshrc`, `~/.cmsh_history`, `~/.cmsh_drives`, `~/.cmsh_quiet`, the colours `CMSH_COLOR_*`, the temporary files `.cmsh_here_*` / `.cmsh_hint.*`, `CMSH_HINT_FILE` (beside `JSH_HINT_FILE`). The old files and names are read while the new ones do not exist (three releases). The prompt says `h:` for home; the texts of the help and the tips say `cmsh`, `h:/`, `0:/`, `#!cmsh`.
* **Added:** 5 tests (the new and the old files, the colours, the prompt).

## 0.0.1 (2026-12-14)
* **Added: the skeleton of `cmsh`**, made from `jsh 0.16.13`: the name, `#!cmsh` and `.cm` for scripts (`.jsh` / `#!jsh` still run), the drive `h:` (home; `f:` stays), the reserved drive names, the first help page (`help/cmsh.txt`).
* **Added: the cover** of the prompt: the logo CMF (the owner's figlet art, font "Big Money-nw"), the name `cmf`, and the facts of the machine (cpu, ram, drives) like neofetch; the old `exshell` text is gone.
