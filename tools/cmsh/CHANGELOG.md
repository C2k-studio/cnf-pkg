# Changelog

## 0.5.2
* **Added: 10 checks in `test.sh`** for what the README listed as open bugs of jsh and that work in cmsh (measured 2026-12-24): `${x%.txt}`, `${x#file}`, `${x%%X*}` / `${x##*X}`, `${x%.*}` / `${x%%.*}` on `file.tar.gz`, `${#x}`, `${x:1:3}`, `${y:-dflt}`, a `;` inside double and single quotes, `$((3*4+1))`: 31 -> 41 checks, all pass.
* **Changed: `README.md` says what is really open**: arrays (`a=(1 2 3)` gives `cmsh: 2: command not found`) and `fg` / `bg`; the other items of the old list are done.

## 0.5.1
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.5.0
* **Added: a command of several lines can be edited in every line** (owner, 2026-12-23: "with New line the cursor cannot be moved into a previous line; Up / Left do not reach it"): **Up** and **Down** move between the lines (a one-line command keeps the history on Up / Down), **Left** at the start of a line goes to the end of the line above, **Right** at the end goes to the start of the next, **Delete** at the end of a line joins the next line, **Enter** runs all the lines (also those below the cursor), **New line** (Ctrl-J) opens a line after the one you are in. The lines after the cursor are drawn below it (`below_text` in `read_command_keys`, drawn by `redraw`; `redraw_cur_end` is the last row of the line itself, `redraw_end` the last row of all); the grey guess is not shown while there are lines below.
* **Tests:** `multiline_test.py` (a pyte terminal over a real pty, 7 checks: three lines on the screen after two Up, the cursor on the right row and column, Enter runs all three, Down goes back, Left at the start goes to the end above, Delete joins, a one-line command still has the history); in `test.sh` (skipped without `pip install pyte`).

## 0.4.13
* **Changed: the grey guess is chosen by what fits, not by the last old line** (owner, 2026-12-23: "find what fits first, do not take the old ones"): `word_guess` (the word that follows the words typed) now comes BEFORE `history_guess` (a whole old line) in `suggestion_full`; a word is chosen by a score: how often it came there (10 each) + how new it is (up to 9) + how often it was typed in this folder in the last 400 lines (`folder_bonus`, 15 each, at most 3) ; `history_guess` offers a line only when it was typed at least twice or within the last 100 lines. Example (30 `git commit -m ...` and 3 `git config ...` in the history, the last one a `git config`): `git co` gave `nfig` before and gives `mmit` now; (a word of a program that is not installed is still offered: the tests of Tab expect it, `cnf install` follows).

## 0.4.12
* **Fixed (a mistake of 0.4.8: keys were lost when a text with a new line was pasted): the keys that come before the answer of the screen are given back, not thrown away** (`finish_line` read up to 5 keys while it waited for the answer to ESC[18t and discarded them: pasting `echo a` + new line + `echo b` ran `showBBB` without its `echo `, and the answer ESC[8;..t reached the command as input; found in the log of the app (`cmf set keylog on`, the owner's session) and made again with the real PtySession). Now `line_key_read` reads, `pq_push` keeps the keys, `line_key` gives them back first and in order; the wait is 60 ms of silence and up to 400 keys.

## 0.4.11
* **Fixed (a mistake of 0.4.8): a resize while a long line is being typed drew the line again on new rows** (found with the real `PtySession`: 60 held keys with a 62 -> 52 column resize in the middle left 18 prompt rows): the width that the screen had answered (`scr_cols`, asked once per prompt) was kept after the size of the pty changed, so the rows to go up were counted with the old width. Now `screen_cols` forgets the answer when `Term::cols()` changes, trusts the pty and asks the screen again.

## 0.4.10
* **Fixed (a mistake of 0.4.9): the prompt was drawn at the top of the screen and the line above disappeared** (owner, 2026-12-23): the reset before each prompt included `ESC[r` (reset of the scroll region), which also moves the cursor to the home position. `ESC[<u` (pop of the keyboard protocol) is taken by the app's terminal as `ESC[u` (restore the cursor) and moved the cursor too. Both are removed; the other resets stay. Found by typing under a `TOPLINE` in the app's `Terminal` (`App3`: the screen had one row).

## 0.4.9
* **Fixed: the screen after a program that changed the terminal** (owner's picture, 2026-12-23: after `exit` of Claude Code the prompt was drawn over the old screen): before every prompt cmsh puts the terminal modes back (`ESC[0m` colours, `ESC[?25h` cursor, `ESC[?7h` wrap, `ESC[r` scroll region, mouse `?1000 ?1002 ?1003 ?1006` off, focus reports `?1004` off, `ESC[<u` keyboard protocol).

## 0.4.8
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.4.7
* **Fixed: after New line (Ctrl-J / Shift+Enter) the line above could not be reached.** At the start of a line made with New line, `Backspace` now joins it to the line above (the cursor goes to the join), and `Left` or `Up` on an empty such line goes back up to edit it; a drawing of the rows is made again from there. Before: the lines above were closed and only a new command from History could bring them back. Checked on a pty (Backspace, Up, two lines).
* **Fixed: a line drawn again on a new row for every key typed (or Left/Backspace)** when the width that the pty holds is not the width of the screen (the picture of the owner, 2026-12-23: `cnf h:/> export` 4 times). Reproduced with the real `PtySession` + `jpty` (pty 80, screen 52). cmsh now asks the screen its width at every prompt (ESC [ 18 t, answer ESC [ 8 ; rows ; cols t, read by `line_key`, never given to the program that is started) and draws with that width (`screen_cols`) from the first answer on: the same test shows no repeated rows after the first command. Before the first answer (the first keys of a session) the pty width is still used.
* **Added: `CMSH_TRACE=FILE` also writes `scr=` (asked, answered).**
## 0.4.6
* **Added: `CMSH_TRACE=FILE`**: every drawing of the line adds one line to FILE (`cols`, `rows`, the width of the prompt and of the line, the cursor, how many rows up it went, the row of the end and of the cursor): to find why a line is drawn again on a new row when the screen of the app and the size that the shell reads are not the same. (The bug of the repeated prompts when typing or deleting a long line could not be made again with the same size: it appears when the pty says 80 columns and the screen has 52.)

## 0.4.5
- TASKS item 20 (GLIBC-PROGRAMS): a program built for glibc Linux (claude from npm: an ELF whose PT_INTERP is /lib/ld-linux-aarch64.so.1) is started through the loader of the package glibc of cnf (elf_interp, is_glibc_loader, glibc_dir, glibc_retry: LOADER --library-path DIR/lib FILE args; the note `(running through the glibc loader of cnf)` once for a shell); with no package the message is `needs glibc (its loader ... is missing): cnf install glibc` (exec_failed_text). The function spawn is now spawn_cmd (spawn is a keyword of the new compiler). test_glibc.py (new): a fake ELF with a missing interpreter and a fake loader.

## 0.4.4
- Descriptors 3-9: `exec 3>file`, `exec 3>&-`, `cmd >&3`, `cmd 4>file`, `exec 5<file`, `read x <&5` (words_of: N> N>> N< N>&M N>&- >&N <&N; is_fd_op, fop_dup, apply_fops, g_fops; run_words parses them; spawn, the forked builtin and the in-process builtin apply them; `exec` with only redirects changes the shell itself).
- test_posix.py: 103 cases, the same as bash (was 100).

## 0.4.3
- Here-documents: the temporary files are removed at the end of the text (run_script_text, here_base), not after the first command: two here-documents in one script work (before: the second file was gone, status 1).
- `readonly NAME[=value]` (builtin; setv and unsetv refuse a locked name, status 1; bash -c stops the script there, cmsh goes on: a known difference).
- Backquotes `cmd` are $(cmd) (words_of, also in double quotes).
- A function defined inside a function (cmd_pos: the { after NAME() opens a body).
- NAME=$(cmd a b) and NAME=$x are not cut into words (run_words, lead_assign): a regression of 0.4.1.
- test_posix.py: 100 cases, the same as bash (was 95).

## 0.4.2
- Names: afengine (was jvp4) in the list of tools. Shell: { } groups and ( ) subshells (also in pipes and with redirects: fold_groups, compound_end, stmt_end, builtins __grp and __sub), read with several names and from a file or here-document, eval, ! negation, break N / continue N, case status after ;; (the ;; test came after the command-position test).

## 0.4.1
* **Fixed: the words of a command are cut where POSIX cuts them** (found by a probe of 70 scripts against bash; `expand_fields`, `exp_value`, the marks \x03 \x04 \x06): the white space of an unquoted `$x`, `${x}`, `$(cmd)`, `$@`, `$*` makes more words (`for w in $x` had one word), a variable in double quotes stays one word (`words_of` marks that `$` with \x04), `"$@"` is one word for each parameter (it was printed as the text `$@`), `"$*"` one word with spaces, an empty unquoted variable is no word, `"*"` and `"$x"` where x is `*` are not patterns (they were), `${#}`, `$#` is 0 at the start, a function gets all its parameters (not only 9: up to 64 are kept, `shift` too) and the words of its call are cut like any command. `$(( $(cmd) + 1 ))` expands what is inside. 73 cases in `test_posix.py` the same as bash.

## 0.4.0
* **Added / fixed (the rest of the gaps of CM-1; every one has cases in `test_posix.py` that give the same as bash, 63 in all):** `cd -` (OLDPWD is kept, the folder is printed), `pushd` `popd` `dirs` (the stack of folders; they run in the shell also when their output goes to a file), `type` says `is a shell builtin` / `is a function` / `is an alias` and `command -v` gives the path of a program and `alias x='...'` for an alias, `set -e` (stops at a failing command; not in a condition, before `&&` `||`, after `!`), `set -u` (`unbound variable`, the command is not run), `set -x` (`+ command` on the error output, in order with the output), `set +e` `+u` `+x`, `set a b c`, `trap 'commands' EXIT` (also `0`, `trap - EXIT`, `trap -p`; it runs when the shell ends, also after `exit`, and keeps the status), `getopts` (flags, values, bundles `-abc`, `--`, `:` silent mode, OPTIND / OPTARG). A builtin in a pipeline (`type echo | cat`, `alias | grep x`, `export | grep x`, `command -v x | cat`) runs in a process of its own and its output goes into the pipe (`spawn`: it was looked for as a program and gave "command not found"; 60 cases in all). Not done: signals in `trap` are accepted and not delivered; `!!`; `jobs` inside `-c`.

## 0.3.6
* **Fixed (gaps of CM-1; expected output from bash in `test_posix.py`):** `local` now makes a variable of the function (`call_fn` keeps the old value in `local_names` / `local_olds` and puts it back when the function ends; it used to be a plain assignment: `f() { local v=in; }` changed the caller's `v`); the positional parameters `$1..$9` and `$#` of the caller come back after a function (they stayed those of the last call); `$1` inside `$(( ))` is the parameter, not the number 1 (`ar_factor`: `$(($1-1))` gave 0, so a recursive function counted wrong); `${x-d}` `${x=d}` `${x+d}` `${x?m}` `${x:?m}` (the forms without a colon test "not set", `?` stops the script with `cmsh: x: m`, `param_exp`, `expand_abort`). 13 cases the same as bash.

## Unreleased
* **Changed: `jgit` is no longer named** (the tool was removed on 2026-12-21; use the real `git`): the list of the tools of the program that the line editor knows and the tip "jgit clone URL ..." now says `git clone URL gets a repository (cnf install git)`.

## 0.3.5
* **Changed: the grey guess shows one step at a time** (owner 2026-12-20): typing `cg` offers `ate` (so `cgate`), not the whole old line `cgate https://...` with the old addresses; the next word is offered on the next step. Test in `tab_test.py`.

## 0.3.4
* **Fixed: an `exit` in a script closed the whole session** (owner: `./configure` of nginx ended with `exit 1`, the session hung and Ctrl-C did nothing). A script of the usual kind (`#!/bin/sh`, `#!/usr/bin/env bash`, `.sh`) whose interpreter is on the phone now runs in a process of its own with that interpreter (so everything a real shell knows works, `exit` ends only the script, Ctrl-C reaches it); a script of cmsh itself (`#!cmsh`, `.cm`, `source`) runs here and its `exit` ends only the script. A test (`test_exit.py`) that fails on the old cmsh.

## 0.3.3
* **Fixed: the error of a tool appeared on the screen while only typing** (`exai --words` showed `unknown command "--words"`): the shell asks a tool for its words (`--words`, else `--help`) while the person types, and the tool's error output was not hidden. The question is now asked with the error output and the keyboard closed (`2>/dev/null </dev/null`). A test in `tab_test.py` that fails on the old build.

## 0.3.2 (2026-12-15)
* **Fixed: Tab did not do what the grey text said** (owner): Tab takes exactly the grey text that is shown (also after a space; "cnf ins" gives the whole line of the history `cnf install clang`); the grey text itself after the name of one of our tools comes from the history, then from the commands of the tool that are typed most. Tests in `tab_test.py`.

## 0.3.1 (2026-12-15)
* **Added: Tab completes the commands and the flags of EVERY tool that cnf installed** (a marker `.NAME.version` is beside it): from its `--words` when it has them, else from the words of its help page (`  airc scan HOST` gives the command scan; the words that start with a dash are the flags).

## 0.3.0 (2026-12-15)
* **Added: Tab after the name of one of our tools completes its commands and its flags** (from `TOOL --words`, design 46): `cnf ` + Tab offers `upgrade`, `install`, ... (the grey text of the history no longer wins over the words; Tab after a space used to insert two spaces); `cnf install --a` + Tab gives `--all`. The tools: cnf cgate task airc airn jex makej ask discli jgit drive cmsize authj fedcpk cmsh (a program of another maker is never started to ask for its words). Tests in `tab_test.py`.

## 0.2.2 (2026-12-15)
* **Added: `cmsh --words`** (design 46: the commands and the flags of the shell, one on a line), and the wrong-flag message says `cmsh` (it said `jsh`).

## 0.2.1 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.2.0 (2026-12-14, not released yet)
* **Added: `cmf`, the settings of the app** (owner: they leave cnf, so that cnf is not tied to the app): `cmf set KEY VALUE`, `cmf get KEY`, `cmf list`, `cmf settings` (the screen), `cmf file`, `cmf reload`, `cmf check`, `cmf help`. It speaks to the app the way `cnf setting` did (the words go to the app as `ESC ] 7777 ; ... BEL`). The other words of cnf that talk to the app (toast, notify, copy, paste, pick, share, open, ...) have not moved yet.

## 0.1.4 (2026-12-14)
* **Changed: the Tab key** (owner: with two names offered, one could not be taken). **Tab takes the best guess at once** (the grey text; when the guess is the first name of the alphabet, the name you typed most comes first). **A second Tab opens a menu** of the other names on the row of the line, the lit one is in the line: Tab, Right and Down go to the next, Left and Up to the one before, **Enter takes the lit one** (it does not run the line), **Esc gives back the line you typed**, any other key goes on typing. What is typed most is counted in the last 3000 lines of the history.
* **Fixed: drive paths have a guess** (`cp 0:/Down` -> `0:/Download/`, `cd h:/pro`, `:/x`): the folder of the drive is listed, what you typed stays as it is, and the hint `(not found)` no longer appears for a drive path that is there.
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
