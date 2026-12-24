# Changelog

## 0.17.11
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.17.10
* **Added: `jbox completion bash|zsh`**: the script that completes the commands and flags of `jbox` from `jbox --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 194 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.17.9
* **Changed (the standard says so): `jbox df` is df of POSIX / GNU** (`do_df`): the columns `Filesystem 1K-blocks Used Available Use% Mounted on` (`-P`: `1024-blocks` and `Capacity`; `-h`: `Size`, `Avail` and units; `-T`: the type; `-k`; `-a`), one line for every mount of /proc/mounts that has blocks (it showed three folders in its own columns before), `df FILE` the mount that holds the file, `Use%` rounded up like GNU, an operand that is not there: `df: PATH: No such file or directory` and exit 1, a wrong option exit 2. Same numbers as the system `df -k` on the phone (`test_df.py`). A link in FILE is not followed (give the real path).

## 0.17.8
* **Added: `jbox --words`** (the words of the tool for the shell and the guess: `# jbox 0.17.8`, then `cmd` / `arg` / `flag` lines; docs/CLI-STANDARD.md section 11): one of the 10 tools of the catalog that did not have it. One `cmd` line for each of the 67 applets and a `flag` line for each flag that `jbox --help` names. Test in `test.sh`.

## 0.17.7
* **Fixed: an unknown option or applet was not a wrong word** (`jbox cat --no-such-option-xyz` printed nothing and exited 0; `jbox --no-such-option-xyz` and `jbox nosuchapplet` said `jsh: ...: command not found` and exited 127): now `jbox: unknown option "..."` / `jbox: unknown command "..."` / `cat: unknown option "..."` with `see: jbox --help`, exit code **2** (CLI-STANDARD section 3). The check (`jbox_wrong_long_option`) looks at the words that start with `--`; the applets that take a command or a text as arguments (`printf xargs time watch env grep sed jq tr yes kill patch`) are not checked, and nothing after `--` is. A link named after an applet (`ls`, `cat` ...) still says `command not found` (127) for a name it does not know, as a shell does. Tests in `test.sh`.

## 0.17.6 (2026-12-13)
* **Changed:** the app needs no root: `rm`, `mv` and `cp` no longer refuse usr/bin, usr/lib, usr/etc (installers and `jurl` work without `login root`). The rule is kept in the source (`needs_root`, switched off) for the own OS / Windows port.

## 0.17.5 (2026-12-09)
* **Fixed:** `ln -sf TARGET LINK` replaces an old link or file of that name (`-f` was not understood, so `ex update jexcmp` ended with `ln: cannot make jexc`); `ln -s` onto a name that is there still fails, and its message says `ln -sf` replaces it. Test added.

## 0.17.4
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.17.3
* **Changed:** the addresses of the repository are `C2k-studio` now (the organisation was renamed); the old ones still lead to the same place.

## 0.17.2
* **Changed:** the help of `jq` shows `jurl URL -o - | jq` (it said `jget`).

## 0.17.1
* **Added:** `--help` ends with examples.
## 0.17.0
* **Added:** `id`, `mktemp`, `readlink` (`-f`), `shuf` (`-n`, `-i`), `comm`, `printenv`, `timeout` (exit 124 when the time is over; stops the whole group of programs it started), `pgrep` and `pkill` (`-f`): more of the basic commands, with tests.

## 0.16.5
* **Added:** `md5sum` (RFC 1321, for compatibility checks, not security) and `file` (a guess of the kind of a file: ELF, PE, PNG, JPEG, zip, gzip, PDF, script, text, data).
* **Fixed:** none.

## 0.16.4
* **Added:** `dir -t` (newest first), `-S` (largest first), `-r` (the other way round).
* **Fixed:** the manual no longer speaks of `ls`: the command is `dir`.

## 0.16.3
* **Added:** `uuidgen` (UUID version 4, and 7 with `-7`; `-n`, `-u`).
* **Fixed:** none.

## 0.16.2
* **Added:** `sleep 0.5`, `sleep 2m`.
* **Fixed:** a word where a number was wanted (`sleep --help`, `head -n abc`) ended in a panic; now it says what is wrong.

## 0.16.1
* **Added:** `tree` shows folders in blue on a screen (`-C` always, `NO_COLOR` never).
* **Fixed:** none.

## 0.16.0
* **Added:** `time COMMAND` (says how long the command ran) and `watch [-n SECONDS] COMMAND` (runs it again and again with a clear screen).
* **Added:** `ip addr` and `ip link` (also `ifconfig`): the interfaces with their flags, mtu, IPv4 address and prefix, made with ioctl, because Android does not let an app open a netlink socket (the real `ip` says "Cannot bind netlink socket"). Routes and changes need root and are refused with a clear message.

## 0.15.2
* **Changed:** `dir` lists the folders first (in order of the letters), then the files (in order of the letters); it sorted all by letters only.

## 0.15.1
* **Changed:** `clear` clears the whole page, the scrollback too (it sends ESC [ 3 J before the clear), not only what is seen.

## 0.15.0
* **Added:** `man cp`, `man mv`, `man rm`, `man diff`, `man patch` and `man jq` show a short manual with examples, held in jbox (no network needed). `jbox help` lists `jq`, `patch`, `df`, `ps`, `hex` and the new flags.
* **Fixed:** `jbox help` did not list the commands added since 0.10.

## 0.14.0
* **Added:** `diff -u FILE1 FILE2` writes a unified diff (3 lines around each change, the form of `diff -u` and `git diff`), and `patch [-p N] [-R] [-i PATCH] [FILE]` applies one: it looks for the old lines near the place the hunk names, changes nothing in a file when a hunk does not fit, makes a new file from a diff of an empty one, and `-R` takes a patch back. A patch made by the system `diff -u` is read here, and the system `patch` reads the one made here.
* **Fixed:** none.

## 0.13.0
* **Added:** `jq [-r] [-c] FILTER [FILE]` picks things out of JSON: paths (`.a.b[0]`, `.[]`, `.["key"]`), stages joined by `|`, `length`, `keys`, `type`, `not`, `select(.v > 2)` (`== != < > <= >=`); `-r` writes strings without quotes, `-c` on one line. It pairs with `jget URL`: `jget URL -o - | jq .name`.
* **Fixed:** none.

## 0.12.0
* **Added:** `cp` and `mv` take several sources and a folder at the end (`cp a.mp3 b.mp3 music/`, `mv *.txt notes/`); `-v` says what is copied or moved, `-n` keeps a file that is already there.
* **Fixed:** none.

## 0.11.0
* **Added:** `cp -r FOLDER TO` copies a folder and what is in it (files byte for byte, the right to run stays). `mv` between drives (`mv Jcmp 0:/`, from the home to the shared storage): the system cannot rename between drives (error 18), so the file or folder is copied and the old one is removed only after the copy had no error. `mv` and `cp` refuse to put a folder into itself.
* **Fixed:** `mv FOLDER 0:/` failed with "the system refused (error 18)".

## 0.10.1
* **Fixed:** `jbox --install` makes a link again when the link in the folder points somewhere else than `jbox` (or points nowhere). In the Jaric app a stale link made `cp` run another program (it cleared the screen). A real file, and a link that already points to `jbox`, are left alone.
* **Added:** none.

## 0.10.0
* **Added:** `df [-h] [FOLDER...]` (size, use, free of a drive), `ps` (the programs you can see: pid, state, memory, cpu, name) and `hex FILE` (the bytes in hex). The web is fetched by `jget` (`jget URL -o -` writes the answer to the screen), not by a second program in jbox.
* **Fixed:** none.

## 0.9.1
* **Fixed:** `jbox --install` made no link for `man` (0.9.0).

## 0.9.0
* **Added:** `man NAME`: the manual of a tool or a library of Jaric (a Markdown file on the phone, `~/.jaric/man/NAME.md`, or the README from GitHub, kept in `~/.cache/jaric/man/`; `man` alone lists the tools; `man language` and `man usage` are the language and the compiler), shown in the pager with headings, code and lists; the pager of `less` is better: long lines are cut at a letter, `/` finds (the matches are marked) with `n` / `N`, `g` / `G`, half pages `d` / `u`, the arrows, Home / End, Page Up / Down, a percent, `h` shows the keys.
* **Fixed:** none.

## 0.8.0
* **Added:** the commands of the system (`usr/bin`, `usr/lib`, `usr/etc` of the app) are changed by root only: `rm`, `mv` and `cp` (into it) refuse unless `JC_ROOT=1`, which jsh sets after `login root` or for `root COMMAND`. Reading is free. A rule that the tools keep, not a wall (Android is below it).

## 0.7.1
* **Fixed:** `rm -r` and `rm -R` did nothing for a folder that is not empty (`rm -rf */` left every folder, without a word). Now `rm -r` removes a folder and all that is in it; a symbolic link inside is removed, not followed; `/`, `.` and `..` are refused; `rm` of a folder without `-r` says so (`is a folder (rm -r ...)`) instead of failing silently with `-f`.

## 0.7.0
* **Changed (dir / ls):** at a terminal the names stand in columns that fit the width of the screen, going down the first column and then the next, like `ls`; sorted without regard to capitals; folders in blue with a `/`, programs in green; names in Thai are measured right (a vowel above or below takes no cell). `-1` one name on a line, `-l` the rights, the size (`-h`: 1.5K) and the name, `-a` the names that start with a dot. Into a pipe or a file: one name on a line, as before.
* **Fixed (cp):** `cp` read and wrote text, so a file with a zero byte (a song, a picture, a program) was cut short. It copies the bytes now, keeps the right to run, copies into a folder, and says clearly when the source is a folder or is missing.

## 0.6.2
* tree: -d (folders only), -s (sizes), and a folder that cannot be read is shown as [cannot read this folder].

## 0.6.1
* less: Esc leaves (the arrows still move).

## 0.6.0
* New: rev (Thai marks stay with their letter), yes, uname, hostname, whoami, realpath, base64 (-d), sha256sum, cmp, paste, fold -w, printf, uptime, free, nproc.

## 0.5.2
* --help and -V work (the standard of the tools: docs/STANDARD.md)

## 0.5.1
* nl (numbered lines) and tac (lines in reverse).

## 0.2.0
* kill [-9 | -TERM | -INT | -HUP ...] PID ...

## 0.1.1
* head, tail, wc, sort, uniq and grep called without a file while the input is the keyboard say what is needed, instead of waiting for typing.

## 0.1.0
* First release.

## 0.5.0
* date, du, stat, xargs, sed (s///), less.

## 0.4.0
* find, ln -s, chmod, cut, tr, diff, tree.
