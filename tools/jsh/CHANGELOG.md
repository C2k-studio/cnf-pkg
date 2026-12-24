# Changelog

## 0.16.17
* **Fixed: `cnf restart` was not known to the shell** (only the old name `ex restart` was): the shell now takes both (`jsh.jex`: the built-in `restart`); the words of `cnf` are completed like the ones of `ex` (`subs_for`).
* **Fixed: test step 26** copied the tool to `bin/ex` and ran `cnf restart` (the test failed before this change, noted in 0.16.14): it copies it to `bin/cnf`; the step passes now.

## 0.16.16
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.16.15
- jsh.jex: the name list uses afengine (was jvp4).

## 0.16.14
* **Added: `jsh --words`** (the words of the tool for the shell and the guess: `# jsh 0.16.14`, then `cmd` / `arg` / `flag` lines; docs/CLI-STANDARD.md section 11): one of the 10 tools of the catalog that did not have it. Test in `test.sh`. **Known, not fixed:** `sh tools/jsh/test.sh` stops at step 26 (`cnf restart`: the screen check fails on the prompt line) **with the code from before this change too** (checked with `git archive HEAD` in a scratch folder): not caused by `--words`.

## Unreleased
* **Changed: `jgit` is no longer named** (the tool was removed on 2026-12-21; use the real `git`): the list of the tools of the program that the line editor knows and the tip "jgit clone URL ..." now says `git clone URL gets a repository (cnf install git)`.

## 0.16.13 (2026-12-13)
* **Added:** `jsh help` (the same page as `--help`, on the standard output, exit 0; a file that is called help is still run); a wrong flag (`jsh --verison`) is marked, the word that was meant is named, the flags are listed, exit 2 (docs/CLI-STANDARD.md).

## Unreleased
* **Changed:** the hint for a tool that is not installed says `(not installed: ex install cam)`; it no longer speaks of Jaric.

## 0.16.12 (2026-12-12)
* **Fixed:** the grey suggestion (ghost text) is marked for the app (`OSC 7777 ; ghost`): the app draws it but does not copy it with the text of the screen (an older app ignores the mark).
* **Fixed:** pressing Enter left the grey suggestion on the screen (it looked like typed text: `mkdir -p kernel` repeated in grey after each Enter); Enter now erases it.
* **Fixed:** the offer to install a missing command (the y/n question of the app) looked at a list written in the code, so it offered names that are not packages any more (`unj`, `gzj`) and did not know new ones (`qrcode`, `exlink`). It now reads the list of packages that `ex` keeps (`.tools.look`, made by `ex tools` / `ex search`; else the list that was true when the shell was made): a name that is in the list is offered, any other name is only "command not found" (with the nearest names, but no question).

## 0.16.11
* **Added:** job control at the prompt: **Ctrl-Z** stops the program in front (`[1]+ Stopped  cmd`), `jobs` shows Running / Stopped with the command, `fg` and `bg` work on stopped jobs (`%N`, `%%`), `disown`, `wait` skips stopped jobs, `kill %N` reaches a whole pipeline and wakes a stopped job. Each command in front has its own process group and the terminal, so **Ctrl-C ends the job and not the shell**. Without a terminal (scripts, pipes) nothing changes. Test `jobs_test.py`.

## 0.16.10
* **Added:** the keys of bash: Ctrl-R (search the history; Ctrl-R again for older, Enter runs), Ctrl-L (clear the screen), Ctrl-Y (put back what Ctrl-K / U / W / Alt-D cut), Ctrl-B / F (a letter left / right), Ctrl-P / N (the history), Ctrl-T (swap two letters), Alt-B / Alt-F / Ctrl+arrows (by words), Alt-D and Alt-Backspace (cut a word). **Tab Tab:** when several names fit, the first Tab adds what they share and the second Tab lists them (the grey text waits). Not yet: Ctrl-Z (job control). Test keys_test.py.

## 0.16.9
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.16.8
* **Changed:** the addresses of the repository are `C2k-studio` now (the organisation was renamed); the old ones still lead to the same place.

## 0.16.7
* **Changed:** the hints and the list of tools name `jurl` and `ex` (the program `jget` is gone).

## 0.16.6
* **Fixed:** a message of the app (`ESC ] 7777 ; ... BEL`) that arrived at the prompt after the program that asked had ended (the web window answering) was typed as a command (`jsh: 7777: command not found`): it is dropped now.

## 0.16.5
* **Added:** `help` and `jsh --help` have the drives (`f:/`, `u:/`, `r:/`) and examples; the name of the shell in `help` is exshell.
* **Added:** `$$` (this shell), `$PPID` (its parent) and `$!` (the last background job) in a word.
* **Fixed:** `kill` with a word that is not a number (or an empty `$NAME`) stopped the shell with `uncaught exception: not a number`: it says `jsh: kill: WORD: no such job or process` and goes on.

## 0.16.4
* **Changed:** the words after a command that takes paths: a file that is there is **light green**, what is not there is **light red** (a folder stays blue, a new name stays plain).
* **Fixed:** new commands of `ex` (`popup`, `tab`, `toast` ...) were not guessed and were marked as wrong: the shell now asks `ex` for its words.

## 0.16.3
* **Fixed:** a command that is there but cannot be started said "command not found (did you mean the same name?)": now it says why (the interpreter it needs is missing, the link points to nothing, it is not executable).

## 0.16.2
* **Fixed:** a script that starts with `#!/usr/bin/env NAME` (or any interpreter path that the phone does not have) said "command not found": jsh now looks for the interpreter in `PATH`. Programs of npm such as `claude` start.

## 0.16.1
* **Changed:** the list of tools names `jexcmp` (the old name jcmp is gone from `ex`).

## 0.16.0
* **Removed:** root: the words `root`, `login`, `signin`, `passwd`, `logout`, `signout`, `root COMMAND` and the root prompt are gone (the owner cut root out). `:/` is home.

## 0.15.13
* **Added:** the compiler has three names (`jexcmp`, the short `jexc`, the old `jcmp`): whichever is installed runs for all of them.
* **Fixed:** `jexcmp` said "command not found" when only `jcmp` was installed (and the hint said the compiler is jcmp): the compiler has two names, the same program, and whichever is installed now runs for both.
* **Added:** real root: on a phone that has `su` (Magisk, KernelSU) that answers 0 to `su -c 'id -u'`, `root` opens its shell and `root COMMAND` runs the command through `su -c`. Without it (or when it refuses) `root` is the admin of the app as before.

## 0.15.12
* **Added:** `NAME=value COMMAND ...`: the variables hold for that command only and are as they were afterwards (`EX_DEBUG=1 ex update`).

## 0.15.11
* **Added:** the new commands of jbox 0.17.0 (id, mktemp, readlink, shuf, comm, printenv, timeout, pgrep, pkill, and md5sum, file) are found by name when the links are not made.

## 0.15.10
* **Added:** Ctrl-W deletes the word before the cursor, Ctrl-K deletes from the cursor to the end of the line.

## 0.15.9
* **Added:** `root` alone is `login root` (it was `root COMMAND` only); `ex` asks for root before install, update and remove once the root password exists.

## 0.15.8
* **Added:** none.
* **Fixed:** a program that crashed or was killed ended without a word; now the shell says which signal.

## 0.15.7
* **Added:** `ex restart` starts the shell again in the same tab and folder, so that an update is used at once.
* **Fixed:** none.

## 0.15.6
* **Added:** the commands `uuidgen`, `jq` and `patch` of jbox are known.
* **Fixed:** none.

## 0.15.5
* **Added:** none.
* **Fixed:** a typed line that reached the edge of the screen erased the line above it; after a change of the width (zoom) the lines above were erased.

## 0.15.4
* **Added:** programs of the packages get `GODEBUG=netdns=cgo`, so that a Go program such as `gh` finds addresses on Android.
* **Fixed:** none.

## 0.15.3
* **Added:** none.
* **Fixed:** pasting several lines ran them one after another at once (copied screen text could run commands and write files); a paste now waits in the line for Enter. Keys typed fast were sometimes written twice by the terminal. Ctrl-Left and similar keys no longer leave stray letters.

## 0.15.2
* **Added:** none.
* **Fixed:** the start screen and the tips named tools that were taken out (jfile, jmanager).

## 0.15.1
* **Added:** programs of the packages get `GIT_EXEC_PATH`, `GIT_TEMPLATE_DIR`, `SSL_CERT_FILE`, `GIT_SSL_CAINFO`, `CURL_CA_BUNDLE` and `TERMINFO` under `$PREFIX`.
* **Fixed:** `git clone https://...` ("remote-https is not a git command") and Python `https` in the packages; a variable text of an added variable could be reused before the program started.
* **Changed:** the removed tools are no longer offered as words.

## 0.15.0
* **Changed:** `fcode` (the editor that was `coderin`) is known: path colours, the hint for a command that is not there.
* **Fixed:** none.

## 0.14.0
* **Fixed:** a program of a package (clang, git, ssh) said `library "..." not found`: the packages were built for the folder of another app; a program under `$PREFIX` is now started with `LD_LIBRARY_PATH=$PREFIX/lib`.

## 0.13.1
* **Changed:** the start page lists `ex doctor`; a tip names `jurl` (it named the old `jget`).
* **Fixed:** none.

## 0.13.0
* **Added:** a command that a message proposes (`jsh: jexcmp: command not found (ex install jexcmp)`, a "did you mean", or a program that writes into `$JSH_HINT_FILE`, as `ex` does) waits in grey at the next prompt; Tab takes it.
* **Fixed:** the hints for a command that is not found know `jex`, `jene`, `ascode`, `jurl` and `jexcmp` (it proposed `jcmp` for the compiler that is not installed instead of `ex install jexcmp`).

## 0.12.14
* **Changed:** `help` is a list of short titled sections (no line longer than 38 characters), not one long line that the screen cut in the middle of a word.
* **Added:** a script that starts with `#!/bin/sh` (or bash, dash, ash, zsh, env sh) or whose name ends in `.sh` is run by jsh itself (the phone has no /bin/sh: `./install.sh` said "wrong format"); the words `set` (options ignored, `set -- a b`), `shift`, `local`, `trap` (ignored) and `command -v NAME`.
* **Added:** while typing, the word after `ex` or `jaric` is checked: a right one stays white, a start of one gets its rest in grey, a wrong one is red with `(did you mean ...?)`.
* **Known gaps (next):** `{ ...; }` groups after `||` / `&&`, and the redirect of the words above (`command -v x > /dev/null`), so the Jexcmp `install.sh` does not run completely yet; use `ex install jex`.
* **Fixed:** `ip` and `ifconfig` run the jbox versions (the `ip` of the system says "Cannot bind netlink socket: Permission denied" in an app).
* **Added:** a folder is entered like a drive: `cd Name:/` (also `dir Name:/sub`) goes to the folder Name here, or to /Name at the root of the system, when Name is not a drive; `cd bin/` enters only a folder that is here; when it is not here but /bin is, the message says so (`cd /bin`); a missing folder and a file are told apart.
* **Added:** the colour of the first word while typing: a tool, built-in, alias or program is bold green; a folder is bold blue; when nothing is found it is bold red.

## 0.12.13
* **Changed:** `cd` alone steps out one level of the drive: from `u:/fomas` to `u:/`, and from `u:/` to home (`f:/`); it went home at once.

## 0.12.12
* **Changed:** `clear` clears the whole page, the scrollback too (it sends ESC [ 3 J before the clear), not only what is seen.

## 0.12.11
* **Fixed:** the start screen still said `jc install X` (the word came after a colour code, so the change to `ex` missed it); the message for the moved commands (`install`, `update`, `unstall`) says `ex` and no longer mentions `jc`.

## 0.12.10
* **Changed:** the prompt starts with `ex` (it was `jc`), and every message, hint and tip says `ex install NAME`, `ex list`, `ex update` (the command `jc` is gone from exshell: `ex` is the command of the system); the libraries of the language are `jex lib ...`.

## 0.12.9
* **Changed:** the start screen says exshell (it said Jaric) and `made in Jex`, the address is github.com/J2k-studio/exshell, and the text is at the left edge (it left 12 empty columns for a picture that only the old Jaric app drew); the user name of a new shell is `exshell`.

## 0.12.8
* **Added:** a program that cannot be started says why, in one clear line, and the exit status is 126: `the file is not executable: chmod +x ./NAME`, `permission denied: a program cannot run from this place (shared storage like u:/ does not allow it). Copy it to f:/ and run it there`, `this file is not a program that this phone can run (wrong format ...)`, `no such file`. A name that is not a command but is a file in this folder gets the hint `run it as ./NAME`.
* **Fixed:** every failure to start a program (not executable, a place that does not allow programs, a wrong format) said `command not found`.

## 0.12.7
* **Fixed:** `jaric setting` printed its title again and again (the title and the help line were longer than the screen, so the last row wrapped and scrolled the screen at every key, leaving a copy of the title in the history). Every line of the screen is now cut to the width of the screen.
* **Added:** none.

## 0.12.6
* **Added:** `jaric settings` opens the settings of the Jaric app in a window (colours, font, size of the letters, keyboard, battery, music).
* **Fixed:** none.

## 0.12.5
* **Added:** the cover has the words of the app (what it is, who made it, where the code is) beside the picture instead of the frame.
* **Fixed:** none.

## 0.12.4
* **Added:** the cover leaves room at its left for the picture of the maker (the Jaric app draws it; other terminals show a blank space).
* **Fixed:** none.

## 0.12.3
* **Added:** `jaric about` opens the window about Jaric and its maker (in the Jaric app).
* **Fixed:** none.

## 0.12.2
* **Added:** the cover says what Jaric is, who made it and where the code is (github.com/J2k-studio/Jcmp); the themes `devc` and `temple` are listed by `jaric theme`.
* **Fixed:** none.

## 0.12.1
* **Added:** a cover on the first screen (name, version, where to start, a tip that changes every day); the file `~/.jsh_quiet` makes it one line again.
* **Fixed:** none.

## 0.12.0
* **Added:** parameter expansion `${x:-d}` `${x:=d}` `${x:+d}` `${#x}` `${x:off:len}` `${x#p}` `${x##p}` `${x%p}` `${x%%p}` `${x/p/r}` `${x//p/r}`; `case WORD in pattern|pattern) ... ;; esac`; `[[ a == pattern ]]` and `!=` (other forms as `test`); `$RANDOM`; `read -r NAME`.
* **Fixed:** none.

## 0.11.3
* **Added:** the new commands of jbox 0.10.0 (`df`, `ps`, `hex`) are known to the shell (they are found from the folder of jsh when no link is in the PATH).
* **Fixed:** none.

## 0.11.2
* **Fixed:** since 0.11.1 only 23 names were sent to jbox when they were not in the PATH (`less`, `find`, `tree`, `man`, `diff` ... were "not found" without the links of `jbox --install`); all the commands of jbox are known again.

## 0.11.1
* **Added:** a name that is not a command gets a hint: `ech` gives `(did you mean echo?)`, the name of a tool of Jaric that is not installed gives `(a tool of Jaric: jc install cam)`, a near name of a tool gives `(did you mean jfile? jc install jfile)`; nothing is guessed for nonsense.
* **Fixed:** jsh asked the small commands (jbox) for every unknown name, and jbox gave the error without a hint; now only the names that jbox knows go to it.

## 0.11.0 (needs jcmp 1.2.4 for the virtual root; the rest works with 1.2.3)
* **Added:** a shell nearer to the real ones: `echo -n`, `-e` (`\\t \\n \\e \\0NNN \\xHH \\c`) and `-E`; `kill` as a built-in with signals (`-9`, `-KILL`, `-s TERM`, `-l`) and jobs (`kill %1`, `%%`); `fg` and `bg`; `jobs` shows `Running` and the ended ones are told once (`[1]+ Done`, also before the prompt); `cd /etc`, `cd /`, `cd /u` read the virtual root of Jaric (the environment `JARIC_ROOT`).
* **Added (the grey text, better):** the history of the commands is kept in `~/.jsh_history` (the folder and the command; the last 3000 are read at the start; a line with a secret in it is not kept), so the grey text and the arrows know what you typed in the sessions before. The grey text chooses the line that you typed most often, in this folder, and lately; a tree of words made from the history guesses the next word (`git` + space gives the usual `status`; `x && git pu` gives `push`: each part after `&&` `||` `;` `|` is a command of its own); `$HO` gives `ME`. Tab still takes the grey text.
* **Fixed:** quotes keep their meaning: `'*.txt'` and `"*.txt"` are not patterns, `'$HOME'` is not replaced, `">"` and `";"` in quotes are words and not operators, `"\\t"` keeps its backslash (only `\\$ \\` \\" \\\\` are made plain inside double quotes).

## 0.10.2
* **Added:** `./script.jsh` (or `dir/script.jsh`) runs a jsh script: the file needs the execute right (`chmod +x`), else jsh says `permission denied (chmod +x NAME)`; arguments become `$1 $2 ... $#`. A script is a file ending in `.jsh` or with `[#jsh]`, `#jsh` or `#!jsh` on the first line.
* **Fixed:** none.

## 0.10.1
* **Changed:** as root the prompt keeps the name `jc` and turns it red (it said `root` in 0.10.0).
* **Added:** `login` (or `signin`) without a name asks `login:` and then the password, like a Unix login; `login root` skips the first question. An unknown name is refused (`no user 'bob'`; root is the only user with a password for now). `passwd` changes the root password (the old one is asked first).

## 0.10.0
* **Added (root):** `login root` (or `signin root`) asks the root password (the first time it is made, twice; kept as a salted SHA-256 in `files/.jaric/root`). As root `:/` is the top folder of the app (`:/usr/bin` holds the commands, `:/home` is home), the prompt says `root`, and `JC_ROOT=1` is set for the tools. `logout` (or `signout`) leaves. `root COMMAND ...` does one command as root and reads its words as root (`root cd :/usr/bin`). With jbox 0.8.0 the commands of the system (`usr/bin`, `usr/lib`, `usr/etc`) are changed by root only; reading is free. A rule that the tools keep, not a wall (Android is below it).

## 0.9.10
* **Changed:** when the tool `drive` is installed (`jc install drive`) the command `drive` is that program (a new drive can get its own new folder: `drive new NAME`); the built-in stays for a shell without it. The drive list is read again after every `drive`.

## 0.9.9
* **Fixed:** a long grey guess (a long old line of the history) wrapped over the end of the row and every key scrolled the screen and printed the line again and again; the grey text is now cut to the room that is left on the row (Tab still takes the whole guess).

## 0.9.8
* **Changed:** the grey text (the guess of the rest of the line) is found in a tree of letters (a trie) built from the history, not by scanning the whole history on every key. The result is the same: the newest line that continues what you typed.
* **Added:** `ghost_test.py` (a pseudo terminal test of the grey text).

## 0.9.7
* **Changed:** installing is done by `jc` only (`jc install NAME`, `jc update [-n]`, `jc unstall NAME`). The built-ins `install`, `update`, `unstall` and `jsh install` are gone; typing them says which `jc` command to use. Hints (`command not found`) and `help` name `jc install`.

## 0.9.6
* **Added:** the built-ins `update [-n]` (jsh and every installed tool that has a newer version; `-n` only shows them) and `unstall NAME` (removes a tool); they use `jc` and fall back to `jget tool`. `install all` now means the same as `update`.
* **Fixed:** the banner said `jsh 0.1`; it and `--version` now show the real version.

## 0.9.5
* **Added:** `jaric keepalive` says how to keep the sessions after the app is swiped away from the list (the notification stays, battery optimisation allowed, the settings of Huawei) and opens the system screen for it (the Jaric app 0.0.109). **Added:** the setting "wake lock (CPU awake)" in "terminal and security" (`wakelock = on|off`): the CPU stays awake while the sessions run.

## 0.9.4
* **Added:** `pwd` has options: `pwd -p` the real path of the system (`-P` too), `pwd -d` only the drive (`f`), `pwd -help` the usage; an unknown option is an error (exit 2). Before, every option printed the same `f:/`.

## 0.9.3
* **Fixed (the prompt `r:/../files/home>` in the app):** the roots of the drives are turned into their real paths before they are compared with the folder you are in. On Android `HOME` is `/data/data/...` (a link) and `getcwd` says `/data/user/0/...`; the two forms did not match, so home was not found as the drive `f` and the prompt fell back to the drive `r` with a cut path. It says `f:/` and `f:/jaric` now.

## 0.9.2
* **Changed:** `jaric` with a word it does not know (for example `jaric assistent`) says "Did you mean: jaric assistant ?" and lists every command, now including `assistant`, `store`, `drives` and `sessions` (the list was old).

## 0.9.1
* **Changed:** `pwd` prints the drive and the path (`f:/jaric`), like the prompt, in full; `pwd -P` prints the real path (`/data/data/.../home/jaric`).

## 0.9.0
* **Changed (the drives, the owner's design of 2026-10-23; replaces the `:/X` letters of 0.8.2):** a path may start with a drive written before the colon: `f:/jaric`, `0:/Download`. **The drive `f` is home** and `:/` with no letter is home too (the same as `~/`): `cp song.mp3 :/Music`, `cd f:/jaric`. `0:` is the phone storage, `r:` the root `/`; `drive new NAME PATH` makes more drives (kept in `~/.jsh_drives`), `drive remove NAME`, `drive` and `jaric drives` list them. A URL (`http://...`) and a name that is not a drive are left alone.
* **Changed (the prompt):** it shows the drive and the folder in it: `jc f:/>` at home, `jc f:/jaric>` in `~/jaric`, `jc 0:/Download>` in the storage, `jc r:/data>` elsewhere; a deep path is cut (`f:/../er/est`).

## 0.8.3
* **Added:** `jaric store` (also `jaric -store`) opens the store of the programs of Jaric: `jaric store` lists them, `jaric store install ID`, `update`, `remove ID` (the tool `jstore`; says how to install it when it is missing).

## 0.8.2
* **Added (drives):** a word that starts with `:/X` is the folder of a drive, so the paths of the prompt can be typed: `:/f` the folder of the app (the parent of home), `:/h` home, `:/0` the phone storage (`/storage/emulated/0`), `:/s` `/sdcard`, `:/p` the prefix, `:/t` temporary files, `:/r` and `:/` the root `/`. `cp song.mp3 :/0/Music`, `cd :/f/home`. A URL or an unknown letter is not touched. `jaric drives` shows the table. (Designed by the assistant, adjustable: docs/os-userland-ideas.md.)

## 0.8.1
* **Added:** `jaric assistant [question]` talks to the assistant xaiorin (runs `xr`; says how to install it when it is missing).
* **Changed:** the item "run scripts from the net" of `jaric setting` works now (`ask`, `never`, `allow`): jget 0.8.0 reads it. It asks at a terminal before it runs a script that `jget -sh` / `-jsh` downloaded.

## 0.8.0
* **Added:** the shell can feed the assistant xaiorin (xr): with the setting `xr_learn = on` (`jaric setting`, section "assistant xaiorin (xr)") every command you type is written as `COMMAND<tab>STATUS<tab>MESSAGE` to `~/.neuron/events.txt` on this phone only (a line that has "password", "token", "secret", "api_key" or "authorization" is skipped; the file stops growing at 400 KB). `xr learn` teaches the assistant from it, `xr forget` deletes it. Off by default.
* **Added:** settings "xr runs in the background" (`xr_autostart`; the Jaric app starts `xr start` with the app) and "xr learns from the shell".

## 0.7.6
* `jaric setting` no longer scrolls and overprints itself: every line is drawn at its place, and when the list is longer than the screen it is a window that follows the chosen item ("more above / more below" in the help line).

## 0.7.5
* `start PROGRAM [arguments]` runs a program in a new tab (session) of the Jaric app (`7777;session;new;COMMAND`; in other terminals nothing happens). `jaric sessions` says how the tabs work.

## 0.7.4
* `jaric setting` is in sections (look, prompt, keyboard and keys, terminal and security, font and cursor, screen, other) with new items: cursor shape, screen rotation, full screen, keep the screen lit, volume keys as Ctrl/Esc (these work in the app 0.0.102); scrollback lines, bell, key vibration, start command and "run scripts from the net" are listed as "(later)": the settings are saved, the app does not use them yet.

## 0.7.3
* The first line of a script may be `[#jsh]` (the owner's form; taken away), `#jsh` or `#!jsh` (comments); `[#jash]` / `#jash` is a settings file of jash and is not run. `jsh script a b` sets `$1`, `$2`, `$0` and `$#`. `$#` is expanded (it was not, also in functions).

## 0.7.2
* A long line (longer than the screen) is redrawn in the right place: the arrows, Home, End and editing no longer start new lines again and again (the cursor goes up to the first row of the line before the line is printed, and the width of colour codes, Thai marks and wide letters is counted).

## 0.7.1
* The prompt keeps the name of the folder you are in whole and shortens only the one above: `jc :/f/home>`, `jc :/h/Jaric>` (short paths stay whole: `jc :/home>`).

## 0.7.0
* `jaric video FILE|URL` plays a video over the terminal in the Jaric app (message `7777;video`), `jaric video stop`.

## 0.6.2
* A long path in the prompt is the first letters of the last two folders: `jc :/f/h>` (short ones stay whole: `jc :/home>`).

## 0.6.1
* --help and -V work (the standard of the tools: docs/STANDARD.md); the version text was wrong (0.5.0) in 0.5.1 to 0.6.0

## 0.6.0
* `jaric setting`: one screen (arrows, Enter, q) for the theme, the font size, the background / text / accent colours, the top bar, the animation and the four colours of the prompt. It writes the plain files (config.local, theme.toml, ~/.jshrc) and the app reads them again when the screen is left (message `reload`).

## 0.5.4
* The mark `>` is white (red after a failure). The colours of the prompt are settings: in ~/.jshrc `export JSH_COLOR_NAME=sky`, `JSH_COLOR_PATH`, `JSH_COLOR_MARK`, `JSH_COLOR_ERROR`; a value is a name (white grey black red green blue sky cyan yellow orange magenta), `#rrggbb` or `r,g,b`.

## 0.5.3
* The mark `>` of the prompt is sky blue.

## 0.5.2
* The prompt is `jc :/home>`: the real path, `:` in front says the drive (`:/` is the root), long paths are cut (`:/../files/home`).

## 0.5.1
* The prompt is `jc ~/ >` (the mark is red after a failure); while typing the first word is green when it is a command and red when it is not.

## 0.4.1
* `clear` and `dir [-a] [FOLDER]` are built in when jbox is not installed (a fresh install can list its files); jaric-core.

## 0.4.0
* `install NAME ...` (also `jsh install NAME`): puts tools of Jcmp-Tools next to jget (it runs `jget tool NAME`); `install` alone lists them.

## 0.3.0
* break and continue, $(( )) arithmetic, read, jobs and wait (a command with & runs in the background and ends its statement), Ctrl-C stops a loop of a script.

## 0.2.0
* Scripts: if / elif / else, while, until, for, functions with parameters and return, command substitution $( ), test and [ ].
* A failed cd sdcard asks the Jaric app to make the link (a private sequence, ignored by other terminals).

## 0.1.2
* A private sequence (ESC ] 7777 ; prompt BEL) after the prompt tells a terminal program where the typing starts (the Jaric app moves the cursor with a tap only inside that line); other terminals ignore it.

## 0.1.1
* New line: Ctrl-J starts another line of the same command (prompt ".. "), Enter runs all the lines.

## 0.1.0
* First release.

## 0.5.0
* Redirections 2> 2>> 2>&1 1>&2 &> <<< and here-documents; tree in the command list.
