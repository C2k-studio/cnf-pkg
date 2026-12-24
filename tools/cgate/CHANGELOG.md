# Changelog (the tool was called jurl until 0.3.x)

## 0.6.15
* **Fixed: `cgate get URL URL ...` (and `-j N`) with many files no longer crawls on a small screen**: the picture of `Cgate::get_many` (library 0.7.1) is never higher than the screen: only the files that run get a line, then `N done, M running, K waiting` and the total. Measured with `jpty -h 12` and 30 files: at most 5 lines up instead of 37, 8 times less output. This build is made with the new library.

## 0.6.14
* **Changed: `cgate -jsh URL` (the old form of `cgate run --shell cmsh URL`) runs the script with `cmsh` when there is no `jsh` in PATH and there is a `cmsh`** (`cmd_run_script`, the new helper `on_path`): a machine with the new shell only no longer fails with "cannot run jsh". With a `jsh` in PATH nothing changes (the old test stays).
* **Added: 1 check in `test.sh`** (`-jsh` with a PATH that holds only a `cmsh`: the script is run by cmsh, the arguments pass): 1 -> 2 checks for `-jsh`, `cgate: 0 failures`.

## 0.6.13
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.6.12
* **Added: `cgate -j N URL URL ...` downloads side by side** (owner, 2026-12-24: "cgate should work in parallel"): up to N files at the same time on threads (`spawn`; default 4, `-j 1` one after the other); the progress bars are off in that mode, each file is told when it is done, in the order of the list; the retries (`-r`) and the mirrors work as before; a missing file is told and the others still arrive (exit 1). Tests: 5 files from a local server arrive byte for byte, `-j 1` and `-j 5` give the same files, 2 of 3 with a missing one.

## 0.6.11 (2026-12-22)
* **Changed: only the bars** (owner, 2026-12-22: "only the [ ] bar, take the radar out"; library cgate 0.6.7): no spinner in front of the file that is coming, `--look radar` is the same as `none`, `Cgate::scene(true)` does nothing; `--look satellite|wave|stream` still draws its picture. `README.md` and the help text of `--look` say so.

## 0.6.10
* **Fixed: a program that waits for the app ends when the session dies** (the terminal is closed) instead of hanging (library exapi 0.1.5: a request to the app watches the terminal). `tools/_gh/check_ctrlc.py` checks Ctrl-C and a dead session on 16 commands: all end within 3 s and leave no process behind.

## 0.6.9
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.6.8
* **Changed: the bar of a download is a sliding marker `[   <>   ]`** with a shaded trail (library cgate 0.6.0): plain, the percent and the speed say how far it is; a finished file is a full green bar.

## 0.6.7
* **Changed: `cgate get` shows only the bars and a spinner by default** (the satellite was the default look; `--look satellite` brings it back).

## 0.6.6
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.6.5
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.6.4 (unreleased)
* Added: `cgate get` draws a picture over the bars on a screen (satellite by default); `--look satellite|wave|stream|radar|none` chooses it. Nothing is drawn in a pipe or with -q.


## 0.6.3 (2026-12-15)
* Library cgate 0.5.0: the download can have the look satellite, wave or stream over its bars (`Cgate::look`); the tool keeps the block of four lines.

## 0.6.2 (2026-12-15)
* **Changed: the look of a download is the block of four lines** (File / the bar / Downloaded / Speed and the time left) for one or two files; more files: a line each as before (library cgate 0.4.0).

## 0.6.1 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.6.0 (2026-12-14, not released yet)
**The commands in the shape of `gh` (docs/design/47-cgate-commands.md; the owner accepted the proposal).**
* **Added: `cgate request URL`** (one request, curl's way: `-X --method`, `-H --header`, `-d --data`, `-u --user`, `-A --agent`, `-I --head`, `-i --include`, `-f --fail`, `-w --write-out`, `-o --output`) and **`cgate run [--shell sh|cmsh] URL [ARGS]`** (a script from the net, run at once; was `-sh` / `-jsh`). Pages: `cgate help request`, `help run`, `COMMAND --help`.
* **Added: long words for every flag:** `--output --dir --jobs --retry --exec --quiet --method --agent --list`, with the short letters unchanged. `cgate --words` lists the commands and the flags (design 46).
* **Changed: the old forms say the new one** (one line on the error output; they work for three releases): `-sh` / `-jsh` -> `cgate run`, `untar` -> `cmsize open`, `-m` -> `mujic`, `--install` / `--update` -> `cnf`.
* `cgate URL` stays as the short form of `cgate get URL` (for good), and the words of curl (`-fsSL`) keep working.

## 0.5.0 (2026-12-14, not released yet)
* **Fixed:** `cgate get --help` and `cgate check --help` gave the page of curl; they give their own page now (gh: COMMAND --help). The text of `--help-all` named `ex`; it says `cnf`.
* **Added: two clear modes** `cgate get URL... [-j N] [-P DIR] [-q]` (several files at once, N at a time, a bar for each file: name, bar, percent, size, speed, time left, and a line for the whole) and `cgate check URL... [-j N]` (a HEAD request to each, all at once: code, size, address; exit 1 when one is not good). They use the library libcgate (`#import <cgate>`: the build needs it, `jex lib install cgate`). The old forms stay as they were.

## 0.4.0 (2026-12-14)
* **Changed: jurl is now cgate** (c = Chemora, gate = the way in and out of the machine to the network; the library will be libcgate). The messages, the help pages and the README say cgate. Started under the old name jurl the program works the same and says `jurl X.Y.Z` for --version; the old name is released as its own entry for three releases.

## 0.3.6 (2026-12-13)
* **Added: `cgate help`** (and `cgate help all`): the help page goes to the standard output and exits 0 (`--help` too); a page that does not exist exits 2.
* **Added: a wrong word says what is wrong** (docs/CLI-STANDARD.md): `cgate untr x` marks the word, says `did you mean:  cgate untar`, lists the commands and exits 2; a wrong flag says `unknown flag` and lists the flags.

## 0.3.5
* **Fixed:** in exshell `cgate --install` and `cgate --update` ask `ex` (`ex install -y cgate`, `ex update cgate`) instead of copying into the folder of the system, which asks for root there.

## 0.3.4
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.3.3
* **Changed:** the addresses of the repository are `C2k-studio` now (the organisation was renamed); the old ones still lead to the same place.

## 0.3.2
* **Fixed:** `cgate untar` wrote files with long names (PAX) under cut names.

## 0.3.1
* **Added:** none.
* **Fixed:** unpacking an archive no longer writes through a link that is already there.

## 0.3.0
* **Added:** a command written for curl works with `cgate` in its place: bundled flags (`-fsSL`, `-LO`, `-sSLo FILE`), long names (`--silent`, `--output` ...), any order; flags that change nothing here (`--compressed`, `--max-time`) are taken. With `-f`, `-S` or `-L` and no `-o` / `-O` the answer goes to the output, as in curl.
* **Added:** a short help with examples; everything is in `cgate --help-all`.
* **Fixed:** `cgate -o FILE URL` (the file name first) showed the help; `-I` with a bundle was refused.

## 0.2.0
* **Added:** at a terminal, after a download cgate says the name and the size of the file it saved.
* **Fixed:** `cgate tool ...` and `cgate -li ...` go to `ex` and `jex` (they went to `jc`, which is gone).

## 0.1.2
* **Fixed:** a link to a page of github.com (`.../blob/REF/PATH`) gave the web page (HTML), so `cgate URL | sh` said "syntax error"; cgate now takes the file from raw.githubusercontent.com and says so.

## 0.1.1
* **Fixed:** every message, the help and the self-update say `cgate` (they said `jget`).

## 0.1.0
* **Added:** `cgate`, the download tool (it was `jget`): `cgate URL`, `-o -O -P -X -H -d -I -i -L`, https, a progress bar.

## 1.2.0
* **Added:** more ways to download. Several addresses at once (`jget URL URL ...`, each saved under its own name and the exit code says when one failed), `-P DIR` (into a folder, made when missing), `-l LIST` (the addresses are in a file, one a line, `#` is a comment), `-r N` (try a failed download again up to N times; `URL1|URL2` is a mirror list, tried in order). Tests for each.
* **Fixed:** none.

## 1.1.0 (needs jcmp 1.2.12.0 to build: `Net::http_exchange`)
* **Added (jget is a curl too):** a request with a method, headers and a body, and the answer on the screen: `-X METHOD`, `-H "Name: value"`, `-d DATA` (`@file` reads a file, `@-` the keyboard; two `-d` are joined with `&`; a body makes it a POST), `-I` (the head only), `-i` (the head, then the body), `-u user:password` (Basic), `-A agent`, `-f` (an HTTP code of 400 or more is an error: exit 22), `-L` (follow redirects: it is on) and `--no-location`, `-s` (quiet), `-w` (the code after the body), `-o FILE`, `-O`. A plain `jget URL` is a download with a progress bar as before.
* **Added:** 8 tests for the requests (a small server in `echo_server.py`).
* **Fixed:** none.

## 1.0.0
* **Changed (jget only downloads):** the install, update and remove of the tools (`jget tool ...`) and of the libraries (`jget -li ...`) moved to `jc` (`jc install NAME`, `jc update`, `jc unstall NAME`, `jc tools`, `jc lib list | install | unstall | installed`). jget is the downloader: URLs, `-o`, `-O`, `-x`, `-m` (songs), `-sh` and `-jsh` (run a script), `untar`, `--install`, `--update`, the progress bar, TLS 1.3 with the check of the certificate, mirrors.
* **Kept for old scripts and documents:** `jget tool ...` and `jget -li ...` are sent to `jc` (when jc is not there jget says how to get it).
* **Added:** the code that jget and jc share is in `core.j` (the downloads, tar, the small helpers).
* **Fixed:** none.

## 0.9.1
* **Changed:** `update` never installs a tool that is not there, and leaves alone a file that jget did not install (python without the marker, a program of the system); only `install` puts a tool first.

## 0.9.0
* **Added:** `jget tool update [-n]` installs **jsh and the installed tools that have a newer version** and nothing else (`-n` only shows the list); it asks one file, `versions.txt` of Jcmp-Tools, for the newest versions. The old `jget tool all` means the same now (it no longer installs every tool). `jget tool unstall NAME` removes a tool and the files that came with it (`xr` and `xaiorin` with neuron, `python3` and `pip` with python, the Library with jcmp); jget and jsh refuse to be removed.
* **Added:** jget writes the marker `.NAME.version` when it installs a tool, so the version of a tool that does not print `NAME X.Y.Z` (python) is known. `JCMPTOOLS_RAW` and `JCMPTOOLS_DL` name another place for the files and the releases of Jcmp-Tools (a mirror, the tests).

## 0.8.1
* **Added:** `build.sh`; the README has the install lines (jget and curl), a short lesson and the license line, as the standard of the tools asks.

## 0.8.0
* **Added (security):** the policy for scripts from the net, `jget -sh` and `-jsh`: setting `run_net` in `etc/config.local` (`jaric setting`, section "terminal and security", now a working item): `ask` (default) shows the size and the first 20 lines at a terminal and asks `Run it? [y/N]`; without a terminal (a script that calls jget) nothing can be asked and it runs as before; `never` refuses; `allow` runs at once. `JGET_CONFIG` names another config file (tests).

## 0.7.6
* `jget -jsh URL [args]` downloads a script and runs it with jsh (the shell of Jaric), like `-sh` does with sh.

## 0.7.5
* `jget untar` and `jget tool` keep the x bit of the files of a tar (a program that comes in the files of a tool can be run).

## 0.7.4
* `jget untar FILE [DIR]` opens a `.tar` or a gzip-packed tar (`.tar.gz`, `.tgz`); the files of a tool may now be packed with gzip. jget imports the library `deflate` (build: `jget -li install deflate`, or J2K_PATH to the library folder).

## 0.7.3
* `jget -m URL ...` puts songs from links in the music folder (~/music, or $MUJIC_DIR) for mujic; `-O` decodes %20 and other escapes in the file name.

## 0.7.2
* Links the second name of a tool after installing it: `unj` (zipj), `gzj` (tarj), and the commands of jbox.

## 0.7.1
* `jget tool all` installs every tool (but jget itself).

## 0.7.0
* `jget tool NAME` also puts the files of a tool next to it (NAME-files.tar of the release, checked with SHA-256, unpacked by jget itself): `jget tool jcmp` installs the compiler and its Library.

## 0.6.0
* `jget tool list` and `jget tool NAME ...`: the tools of Jcmp-Tools (jsh, jbox, jpty, coderin, makej ...) are put next to jget, checked with their SHA-256 (jbox also links its commands). This is how the Jaric app gets the tools it does not carry.

## 0.5.2
* The repository is now **Jcmp-Tools** (tools of J2K in one place; jget lives in `tools/jget/`). `jget --update` reads the newest version from `tools/jget/LATEST` and downloads the release `jget-vX.Y.Z` of Jcmp-Tools. Nothing else changes for the user. The old address `github.com/J2k-studio/Jget` still leads here.

## 0.5.1
* `jget -li unstall NAME` removes a library (shorter; `remove` and `uninstall` still work).

## 0.5.0
* **`jget URL | sh` works**: when the output of jget goes to a pipe or a file (not a terminal) and there is no `-o`, the data goes there (like curl); in a terminal it is still saved in a file named after the address. `-O` saves in a file with the name of the address even in a pipe.
* `jget -li install gfx` installs `canvas` and `screen`; the libraries that come with jcmp (stdlib, math, vector, matrix, cpu) are known: nothing to install; `simd`, `quat`, `complex`, `stats`, `canvas`, `screen` are downloaded.
* The end of a very short download says `in 0:00 (2.2 MB/s)` and not `0 B/s`.

## 0.4.3
* The source uses `Sys::` instead of numbers of system calls (the library of jcmp 0.9.186). Nothing changes for the user. Test servers of `test.sh` no longer stay running.

## 0.4.2
* **A better progress line**: `[#########>         ]  50%  13.1 MB / 25.9 MB  844.9 KB/s  ETA 0:15`; the speed is that of the last second, the bar fits the width of the terminal; when the size is not known a block goes to and fro with the size, the speed and the time; at the end `[##########] 100%  25.9 MB in 0:31  (840.1 KB/s)`. (From the library of jcmp 0.9.185.)
* The repository is now called **Jget** (the old address still works); the program is still `jget`.

## 0.4.1
* A downloaded **script (#!) or program (ELF) is made executable by itself**; one that already is executable is left alone; an ordinary file is not touched. `-x` still does it for any file. (No hint about scripts any more.)

## 0.4.0
* Easier to use after a download: `-x` makes the file executable; a downloaded script that is not executable gets a hint (`sh NAME`); `jget -sh URL [args]` downloads a script, runs it at once and deletes it (what `curl URL | sh` does).
* `jget --install [DIR]` copies the program into the folder of commands (`$PREFIX/bin` on Termux, else `~/.local/bin`); `jget --update` replaces it by the latest release after checking the SHA-256.

## 0.3.1
* TLS also speaks AES-128-GCM (from the library of jcmp 0.9.184): more servers are reached. Needs jcmp 0.9.184 to build.

## 0.3.0
* **https:// is fetched by jget itself**: TLS 1.3 written in J2K (from the library of jcmp 0.9.183), with the check of the certificate chain, the name, the dates and the trusted roots (the system's, or the file in `J2K_CA`). No curl or wget is needed for http:// and https://.
* A certificate that is refused (not trusted, wrong name, expired, bad proof of the key) is reported and **not** retried with curl; a server that only knows older protocols is still fetched by curl or wget.

## 0.2.0
* The first release as a project of its own (before: an example of the J2K compiler repository).
* Downloads a **file** (any size, any bytes) to disk as it arrives, with a progress bar (percent, size, speed) on a terminal; `jget URL` names the file after the address; `-o FILE`, `-o -`, `-q`.
* `http://` is fetched by jget itself; `https://` and others by curl or wget (written to `NAME.part` and renamed when whole).
* Libraries: `-li list | install | uninstall | installed`; several indexes (mirrors) in `JGET_INDEX`; several addresses (`a|b`) for a library file; the SHA-256 is checked before installing.

## 0.7.2
* jget tool zipj links unj too (like jbox).
