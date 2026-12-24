# cnf changelog (the tool was called ex until 0.17.x)

## 0.35.36
* **Fixed: `cnf update` / `cnf install` of many files no longer crawls on a small screen** (owner, 2026-12-24: 21 tools = 42 files, the lines were printed again and again and the download went "bit by bit"): the download picture comes from the library `cgate` 0.7.1 (`Cgate::get_many`): it is never higher than the screen now, only the files that run get a line (`N done, M running, K waiting`). Measured with `jpty -h 12` and 30 files: at most 5 lines up instead of 37, 8 times less output. This build is made with the new library (nothing in the code of cnf changed).

## 0.35.35
- recipe.j, cnfdb.j, build.j: the build folder and the rollback folder were never really removed (Dir::remove removes only an empty folder): a second build of a recipe put the stage folder inside the package again (files/stage/...); now remove_tree. test_recipe.py: a second build gives the same members. pkg/glibc/make.sh (new): makes the package glibc-VERSION-linux-arm64.cpk from the glibc runtime of Termux (the loader, libc, libm, libdl, libpthread, librt, libresolv, libgcc_s and the copyright texts: 1.97 MB packed, 4.8 MB installed).

## 0.35.34
* **Changed: the package file made by `cnf build --recipe` is named `NAME-VERSION-PLATFORM.cpk`** (was `.cnfpkg`, the first name of 0.35.29 .. 0.35.33; the owner: the file name is `.cpk`). `cnf install FILE.cpk` tells the two kinds of `.cpk` by the first bytes: a gzip tar (1f 8b: a package of tools and libraries made by `cnf build`) or a zip (PK: a program package with a manifest.toml); a file with the old name `.cnfpkg` still installs.

## 0.35.33
- SECURITY: (1) core.j untar_plain: a tar that makes a link `l` and then a file `l/x` wrote outside the folder; new tar_through_link refuses any name whose folder on the way is a link. (2) cnfdb.j cmd_install_cnfpkg: `cp -R files/.` copied everything in the package, also files and links that META does not list (no hash, no path check); now cdb_walk lists the files, a link or an unlisted file refuses the package, and the prefix may not hold a quote (it goes into a shell line). (3) the folder of the unpack was never cleaned (Dir::remove removes only an empty folder): the files of an earlier package were copied again with the next one; now remove_tree. (4) core.j remove_tree followed a link to a folder and deleted what it points at; now it unlinks the link. test_hostile.py (new): 3 hostile packages and a link-in-package are refused, a good one installs; the old binary fails it.

## 0.35.32
- fetchmany.j prefetch: 8 files at a time instead of 4 (Cgate::get_many). Found with a local server: a slow or silent file holds the whole batch (the library cgate has no stall timeout and returns only when all files are done): asked of the library window.

## 0.35.31
- SORT-AZ (owner 2026-12-23): every list is A to Z, case ignored: core.j az_name, az_cmp, sort_az (new); cnf.jex search_all (tools.txt lines), list_installed (marks), do_list, cmd_words_export (cmd lines), cmd_words; pkg.j pkg_list, pkg_search, pkg_search_marked (lines collected, sorted, printed); manage.j cmd_list, cmd_installed, cmd_pack. Before: the order of the file or of the mirror. test_sort.py (new): 9 lists fed in a mixed order; the old binary fails 8 of them.

## 0.35.30
- cnf.jex, manage.j: the name lists and the helper `afengine-audio` use afengine (was jvp4).

## 0.35.29
* **Added: the package file is installed with an exact record** (new file `cnfdb.j`: `cmd_install_cnfpkg`, `cmd_cdb_remove`, `cmd_cdb_files`, `cmd_cdb_which`, `cmd_cdb_verify`, `cmd_cdb_rollback`; orders/CNF-PKG-SYSTEM.md step 3): `cnf install FILE.cnfpkg [--prefix DIR] [--force]` checks every file against the sha256 in META (a difference: exit 1, nothing installed), refuses a file that another package owns (unless `--force`), copies below the prefix (`$CNF_PREFIX`, default `$CNF_HOME`, default `~/.cnf`) and writes `$CNF_HOME/db/NAME` (`version`, `platform`, `depends`, then `SHA256  PATH` per file). A second install of the same name keeps the old files in `$CNF_HOME/rollback/NAME`. New commands: `cnf files NAME`, `cnf which FILE`, `cnf rollback NAME`; `cnf verify NAME` and `cnf remove NAME` use the record when NAME came from a package file (else the old behaviour). Test: `test_cnfdb.py` (14 checks). `cnf --words` lists `files`, `which`, `rollback`.

## 0.35.28
* **Added: `cnf build --recipe FILE [--out DIR]`** (new file `recipe.j`: `recipe_get`, `recipe_all`, `recipe_problem`, `recipe_files`, `recipe_step`, `cmd_build_recipe`; orders/CNF-PKG-SYSTEM.md step 2): reads a `key: value` recipe, fetches the source and refuses it when its sha256 differs (exit 1, nothing built), runs the `build:` steps in `$CNF_HOME/build/NAME-VERSION` (default `~/.cnf`), copies the `install:` lines (`FROM -> TO`) into a staging folder, runs `test:`, and packs `NAME-VERSION-PLATFORM.cnfpkg` (a tar.gz with `META` listing each file with its sha256, and `files/`). A recipe that is wrong exits 2, a failed step exits 1 with the last 20 lines of the log `$CNF_HOME/logs/NAME-VERSION.log`. Not yet: `jexcmp-tool`, installing the package, dependencies (steps 3 and 4). Test: `test_recipe.py` (6 checks, a local fixture).

## 0.35.27
* **Added: `cnf completion bash|zsh`** (docs/CLI-STANDARD.md section 6; function `cmd_completion` in cnf.jex): prints one generic script that completes every tool of the folder of `cnf` from `TOOL --words` (the `cmd` lines for the first word, the `-` words of the `flag` lines), so no tool needs its own completion; another shell name exits 2. Test: `test_completion.sh`, run by `test.sh`.

## 0.35.26 (2026-12-22)
* **Added: `cnf --complete [--web] WORD...`: the words for Tab** (owner, 2026-12-22: "Tab guesses `cg` -> `cgate` first, the web behind it, not the whole web at once; a guess only from names that exist; nothing matches -> nothing offered"): the last WORD is the part being typed (it may be empty); one candidate on a line; matched by the beginning of the word. A command: the words of cnf (`cnf --complete ins` -> `install`). A flag: the flags of that command (`install --a` -> `--all`). A name: **the installed tools first** (the `.NAME.version` markers next to cnf), then **the names of the list that is here** (`.tools.look`, kept by `cnf search`), in a-z order, and **the web list only with `--web`** (read into a file of its own, `.tools.complete`, that is removed; `.tools.look` is not touched); `update` / `unstall` / `verify` and the other commands offer only what is installed. When nothing matches nothing is printed and the exit code is 1; no network is used without `--web`. New `tools/cnf/test_complete.py` (10 checks, the expected lists written by hand from these rules), run by `test.sh`. New functions `cmd_complete`, `complete_add` in `cnf.jex`. `cmsh` does not call it yet (it has its own Tab: the design S2 of A says a tool gives its own `--complete`).
* **Tested: the install scripts without the network** (CN-3): new `tools/cnf/test_install.py` (20 checks, run by `test.sh`): `install.sh` and `cnf install` / `cnf update` against a local fixture (`JCMPTOOLS_RAW` / `JCMPTOOLS_DL` with `file://`): a good install, a wrong checksum (nothing installed, the message says the checksum does not match), a missing file, two tools, the newest version replacing an old one, `--dir` (install.sh), a name that is not in the list (the message says `cnf tools` / `cnf search WORD`). The expected words are written in the test by hand; the file state (installed or not, what the tool prints) is checked outside the program.
* **Removed: the dead code of the radar** (CN-1; the radar was switched off in 0.35.25, this takes out what was left). Totals: the sources of `cnf` (`tools/cnf/*.j` and `cnf.jex`) 4687 -> 4249 lines (by `wc -l`); `fetchmany.j` 585 -> 229, `manage.j` 988 -> 964, `core.j` 511 -> 484, `scanup.j` 158 -> 144, `bugs.j` 167 -> 161, `status.j` 73 -> 64, `cnf.jex` 1199 -> 1197. Functions gone (each with 0 callers when it was deleted): `lock_ask_radar`, `pic_blips_locked`, `pic_hold_start`, `pic_show`, `pic_finish`, `scan_draw`, `scan_end`, `scan_end_quiet`, `pic_put`, `radar_tick_sound`, `pic_blips`, `pic_cols`, `pic_dot`, `pic_hold_stop`, `search_picture`, `scan_ask`, `satellite_ask`, `scan_sound`, `scan_begin`, `pic_start`, `pic_init`, `pic_erase`, `nl_count`, `pic_live`, `download_look`, `state_dot`. Variables gone: `g_hold_pid`, `g_radar_t0`, `g_pic_lines`, `g_pic_t0`, `g_pic_tick_at`, `g_pic_list`, `g_pic_verb`, `g_pic_init`, `g_ping_played`, `g_scan_log`, `g_scan_live`, `g_scan_hit_sound`. `lock_ask(question, above)` is `lock_ask(question)` (the second argument was never read). `state_tag` has no colour branch (it was always the plain letters), `map_legend` is the plain text. What `cnf` prints is the same: 9 commands on a local fixture (`--help`, `help install`, `install`, `list`, `search` x2, `scanup`, `update`, `tools`) identical before and after, `sh tools/cnf/test.sh` ok, the build has the same 5 warnings (none new). The library `anim` keeps its radar (`airc`, `compass` use it).
* **Removed: three dead functions of the old radar** in `fetchmany.j`: `lock_ask_radar` (59 lines; 0 callers), `pic_blips_locked` (24; only `lock_ask_radar` called it), `pic_hold_start` (22; only `lock_ask_radar` called it): 585 -> 477 lines. `sh tools/cnf/test.sh` ok (43 s), the build has the same 5 warnings, and the output of 9 commands (`--help`, `help install`, `install`, `list`, `search` x2, `scanup`, `update`, `tools`) on a local fixture is identical before and after (CN-1).
* **Removed: the radar calls of `cnf scanbug`** (`bugs.j` `cmd_scanbug`): `scan_begin()`, `g_pic_verb = "testing"`, two `scan_draw(...)`, two `pic_dot(...)`, `if g_scan_live { sleep }`, `scan_end()`: all did nothing (the radar is off); 167 -> 161 lines; the lines `ok NAME` / `BUG NAME` are the same (`test_bugs.py` ok; 9 outputs identical; 5 warnings as before) (CN-1).
* **Removed: the radar calls of `cnf scanup`** (`scanup.j` `cmd_scanup`): `scan_begin()`, three `scan_draw(...)`, two `pic_dot(...)` with the code that only chose their colour (`st`, `bw`, `pdot`), the unused `tools_count`, `if g_scan_live { sleep }`, `scan_end_quiet()`; the lines `old` / `ok` / `new` and the summary are the same (`test_pkgscan.py` ok, 9 outputs identical, still the same 5 warnings) (CN-1).
* **Removed: `search_picture`** (`fetchmany.j`, 39 lines: its first line was `if !pic_live() { return; }`) and its one call in `search_all` (`cnf.jex`); 477 -> 437 lines in `fetchmany.j`; `cnf search WORD` prints the same (tests ok, 9 outputs identical, the same 5 warnings) (CN-1).
* **Removed: the radar calls of `cnf update`** (`manage.j` `cmd_tool`): `scan_draw(...)` x2, `pic_dot(...)` x2, the block `if shown == 0 && g_scan_live { ... spin 3.2 s ... }`, `scan_end()`; tests ok, the 9 outputs identical, the same 5 warnings (CN-1). **A trap found by the output diff:** removing `scan_begin()` too made `cnf update` panic ("the String is null" in `scan_ask`): `scan_begin` -> `pic_init` is what sets `g_scan_log`, which is null before; the tests did not catch it, the diff of the outputs did; the call stays until the strings are gone.
* **Removed: the radar calls of `cnf install`** (`manage.j` `cmd_tool`): `pic_hold_stop()`, the block `if wanted.len >= 2 { pic_start(); ... pic_dot ... g_pic_verb ... }`, `pic_show(...)` x2, `pic_finish()`, the `pic_dot(...)` after each tool, `pic_init(); g_pic_list = "";`, and the branch `if wanted.len >= 2 && pic_live() && g_pic_lines > 0 { g_scan_log = ... } else { jout << "installed ..." }` (always the else) -> `jout << "installed ..."`; tests ok, 9 outputs identical, same 5 warnings (CN-1). **One call is kept on purpose:** `tool_state(...)` in the loop that prints `found: NAME - what`: it was only for the colour of a dot, but it reads `pack/status.txt`, and when that file cannot be read its error line is on the screen (the fixture shows it): removing the call removes one network request and that line, i.e. it changes the output: A decides.
* **Removed: 11 functions of the old radar that nothing calls any more** (after the calls above were taken out): `fetchmany.j`: `pic_show` (12 lines), `pic_finish` (5), `scan_draw` (9), `scan_end` (9), `scan_end_quiet` (8), `pic_put` (12), `radar_tick_sound` (6), `pic_blips` (20), `pic_cols` (6), `pic_dot` (16): 437 -> 325 lines; `core.j`: `pic_hold_stop` (9) and its call in `err()`: 511 -> 500 lines. Tests ok, the 9 outputs identical, the same 5 warnings (CN-1).

## 0.35.25 (2026-12-22)
* **Removed: the radar, its spinner and its sounds** (owner, 2026-12-22: "only the [ ] bar, take the radar out"): `pic_live()` in `fetchmany.j` is always false (no picture for `cnf install`, `update`, `scanup`, `search`, `scanbug`, no dots, no `radar_tick`, no `radar_ping`, no `target_lock`), `download_look()` is always `none` (`CNF_LOOK` is not read); a download shows only the bars of the library cgate.
* **Changed: the question `[y/n]` keeps working without the radar** (`fetchmany.j` `lock_ask`): on a screen it is written in red and ONE key answers it (`y` goes on; `n`, Esc, Enter, Ctrl-C do not); without a screen or with `NO_COLOR` it is a line, as before. (First try: only the line question was left and the screen waited for Enter after `y`: found by `test_lock.py`, fixed in the same step.) The old function with the radar stays as `lock_ask_radar`, not called.
* **Changed: the tests** `test_lock.py` (no frame is drawn over itself, no TARGET LOCKED, no spinner letters, the question is red, `y` installs, the end is written; the fixture has `raw/pack/status.txt` and `raw/sources.txt`), `test_noisy.py` (the text of a tool is not on the screen, no frame), `test.sh` (the check "two tools = two rings" is gone). `sh test.sh` : all ok.
* **Changed: README.md and the help of `scanup`** do not talk of a radar.

## 0.35.24
* **Added: a tool comes from the repository of its owner** (owner, 2026-12-21: "cnf pulls from the repository of the tool itself, and when it updates it looks at that repository whether a release is out"): `sources.txt` in the root of cnf-pkg (`NAME OWNER/REPO [TAG]`; first line: `simucli C2k-studio/simu-cpu`), read by the new `tool_sources_text`, `tool_source` (`manage.j`). `repo_latest` reads the newest tag that fits the pattern from `https://github.com/OWNER/REPO/releases.atom` (no API, no token, no rate limit); `repo_base` makes the address of the files of that release. `cnf update` (the scan) and `cnf install` use the version of the repository before the one of `versions.txt`, download the program and `SHA256SUMS` from that release and check the checksum as before; a tool with no line, or a repository that cannot be read, is taken from the releases of cnf-pkg (nothing is said when the list or the file `cnf-package.txt` is missing: the messages are muted).
* **Added: the repository can declare itself**: `cnf-package.txt` at the root of the repository (`NAME TAG`, the tag holds `{V}`), read by `repo_declared_tag`; used when the line of `sources.txt` has no tag and for `--repo`. `simu-cpu` has one (`simucli v{V}`).
* **Added: `cnf install NAME --repo OWNER/REPO`** (one run, a repository that is not in the list): the same download and the same checksum; when the repository has no release that fits, it **stops** with `cnf: no release of NAME was found in the repository ... nothing was installed` (it does not fall back to cnf-pkg: tested with `nobody/none`). The help (`cnf help install`) and the README show it.
* **Added: the record**: `cnf history` shows `[taken from the repository OWNER/REPO]` for a step that came from a repository (`history.j`; the file `.cnf-history` keeps `from OWNER/REPO` after the old version). `cnf update -n` is the look-only check of what each repository has.
* **Tested in a temporary folder with fake old tools** (the tools of the person were not touched): a list that says `simucli 0.6.1` while the repository has `v0.6.16`: `cnf update` finds 0.6.16 from the repository, installs it, the checksum is checked, `simucli --version` says 0.6.16, the history line says where it came from; `--repo C2k-studio/simu-cpu` installs a tool that is not installed; `--repo nobody/none` installs nothing and says why.
* **Not done yet: `jexcmp` is not in `sources.txt`**: the release of Jexcmp has no `jexcmp-files.tar` (the library of the compiler) that `cnf` needs next to the program; it is added to the list when the release of Jexcmp carries that file.
* **Fixed: the picture of the radar stayed on the screen after `cnf update` / `cnf install` of several tools** (owner: "the frame sticks, it is not smooth"). Found with a terminal that was simulated from the raw bytes: after `y` the frames of the three writers of the picture (cnf, the process that keeps the radar turning, and the bars of Cgate) went up by the height that each had counted for itself; one frame was drawn with no count (two frames of 15 lines in a row, then an up of 15), and the picture ended 2 to 3 lines lower than where it began, so the erase at the end (up by 16 lines) left the first lines of the radar on the screen for good.
* **Changed: `pic_put` and `pic_erase` (`fetchmany.j`) no longer count lines.** Every frame is drawn from the top of the picture, ends with `ESC[J` (what is left of a longer frame is cleared) and with the cursor back at the TOP of the picture (the number of lines to go up is counted from the text that is really written, `nl_count`); taking the picture away is `ESC[J` alone. The jump after `y` (`pic_put(page2, 12)` followed by `ESC[12A`) is now one `pic_put`.
* **Tested in a simulated terminal** (a pseudo-terminal and a small screen emulator, only in a temporary folder with fake old tools; the tools of the person were not touched): `cnf update` with `y` and with `n`, 60, 90 and 120 columns, 30, 40 and 50 rows: no line of the radar is left (before: 3 lines of the radar left with `y` at 90 x 40).
* Needs the library `cgate` 0.6.6 (it clears the last frame of the held picture when it ends the process: Jcmp-libs).

## 0.35.23
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.35.22
* `cnf unstall jvp4` also removes its helper `jvp4-audio` (the helper comes in `jvp4-files.tar`, next to the program).
* `<zipcore>` comes from Jcmp-libs (no local copy).

## 0.35.21
* **`cnf unstall authcli` asks about the vault** (owner, 2026-12-20: "unstall does not ask to delete the memory"): the keys of authcli are in `~/.authcli` (and `~/.authj`), not in the standard places that were asked about. Now it asks `delete them too? [y/n]` and says that the keys cannot be made again; `-y` does NOT delete them (it asks anyway at a terminal, and keeps them without one).
* **Bug fixed: a long trail of radars on a short screen** (owner, 2026-12-19: `cnf install authcli` left pieces of the radar all over the screen). The radar page is up to 22 lines; on a screen with fewer than 26 lines it scrolled and every frame stayed. Now such a screen gets the bars only (no radar).
* One radar from the question to the end (owner, 2026-12-19): after `y` the radar of the question goes on turning (it did not: the picture stood still for seconds while the lists of versions were fetched), and the radar of the download takes over at the same place of its sweep (library cgate 0.6.3: `radar_from`, `hold`). The lines `installed X` are written under the radar as a log while it turns; at the end the radar goes and the log stays.

## 0.35.20
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.35.19
* **Added: `cnf build NAME`, and `cnf install NAME` builds by itself** when there is no ready package but a recipe exists (nginx first): it asks y/n, installs what the recipe needs (clang, make, zlib, pcre2, openssl, libcrypt, python), fetches the source of the authors, builds it with the paths of THIS phone and installs the result like a package (`cnf unstall nginx` takes it away). Tried: nginx 1.26.2 built in about 5 minutes and answered HTTP 200. **Automatic parts:** the jobs follow the cores of the phone; the logs of a build that failed are kept in usr/var/log/cnf-build/NAME; the work folder is cleaned; the source is cached (~/.cache/cnf-src); a recipe line `# test: COMMAND` is tried after the install and a program that does not run is taken away again. Lesson: docs/BUILD-A-PACKAGE.md (cnf-pkg).
* **Fixed: `cnf install nginx` said "cannot read nginx" when a folder called nginx was in the current folder** (any file or folder with the name of a tool was taken for a package file). A bare name is always a tool now; a package file is `FILE.cpk` or a path to a file. A link (`cnf install https://...`) said "cannot read" or nothing: it says that a link is not a name and what to do.

## 0.35.18
* **Fixed: a program that waits for the app ends when the session dies** (the terminal is closed) instead of hanging (library exapi 0.1.5: a request to the app watches the terminal). `tools/_gh/check_ctrlc.py` checks Ctrl-C and a dead session on 16 commands: all end within 3 s and leave no process behind.

## 0.35.17
* **Fixed: pieces of the radar were left on the screen after `cnf search` / `cnf scanup`.** To tell the version of a tool cnf runs it (`--version`), and what a tool writes to the error output (xxd, "CANNOT LINK EXECUTABLE", a usage page of unzip) went to the screen in the middle of the picture, so the next frame did not start where the last one did. The tool is now run with its error output and its keyboard closed. A test in a pty with a noisy tool (`test_noisy.py`: it fails on the old cnf).
* **Changed: after the answer y the screen is not cleared** (owner: "smooth"): the list and the red question go, the radar stays where it is and the radar of the download is drawn over it. The trail of the bar is `#` (library cgate 0.6.2).

## 0.35.16
* **Added: `cnf scanup` and `cnf search` look at the PACKAGES of cnf-pkg too** (clang, rust, python, nodejs, git ... every package that brings a program): the radar has a dot for each, the log says new / ok / old with the version and the size of the download (`new  rust 1.100.1  (package, download 250 MB)  (not installed)`); a library that only others need is not listed. The summary says "tools and packages". A test (`test_pkgscan.py`, a local list and a local server).

## 0.35.15
* **Changed: after the answer y the radar does NOT go away: it goes on turning during the download** (a dot for each file: grey waits, yellow comes, green is done) with the bars (and the spinner) under it, and goes when the download is finished; then the lines of what was installed stay. `CNF_LOOK=none` is only the bars. (Library cgate 0.6.1.)

## 0.35.14
* **Added: `cnf scanbug [NAME...]`** tests the installed tools (`--version`, `--help`, `--words` must answer and must not crash) on a radar and writes the result in a log of its own (`~/.local/share/cnf/bugs.log`); **`cnf report TOOL "text"`** writes a bug that a person saw into the same log and prints the text of an issue and the command that sends it (nothing is sent by cnf). `cnf scanup`, `cnf search` and the radar tell a tool that failed here (or was reported) red: BUG. A new version of the tool starts clean. A test in `test_bugs.py`.

## 0.35.13
* **Changed: the bar of a download is a sliding marker `[   <>   ]`** with a shaded trail (library cgate 0.6.0): plain, the percent and the speed say how far it is; a finished file is a full green bar.

## 0.35.12
* **Fixed: the radar shows exactly the tools that will be brought** (owner: "as many tools to download as there are, that many dots"): before the question the dots are the tools to install (a green ring: it can be installed, a red ring: broken), not what the search had looked at. A test with two tools (two rings).

## 0.35.11
* **Changed: the lock-on is a RING on every dot, not a cross** (owner): green ring = it can be installed, red ring = broken or obsolete; the words say TARGET LOCKED (red when something is broken).

## 0.35.10
* **Changed: the radar is not hazy and white in the app cmf any more**: while the picture is drawn over itself the program asks the app for no glow on new letters (`OSC 7777;glow;off`, library anim 0.9.0); it gives it back when the picture is gone.

## 0.35.9
* **Changed: the question before an install is on the radar that LOCKS ON** (owner: "no satellite in the download"): the radar turns, after a moment TARGET LOCKED (a red X on the radar, the sound `target_lock`), the question is written in RED `[y/n]`; y: the bars with a spinner (library cgate 0.5.2), and the end. The satellite is no longer the default look of a download (`CNF_LOOK=satellite` brings it back). A test in a pty (`test_lock.py`).

## 0.35.8
* **Changed: a package file is a `.cpk`** (`cnf info FILE.cpk`, `cnf install FILE.cpk`, `cnf run ID|FILE.cpk`; owner: ".jc is .cpk"). The old name `.jc` still works. The file is the same zip file as before; the binary format of design 45 comes later.

## 0.35.7
* **Added: the end of an install, an upgrade or an update is heard** in Termux and other terminals too (library animsfx 0.4.0: a player of the machine plays the sound; the app cmf as before; the bell where nothing else is). The tick of the radar and the first hit of a search sound only where a sound can really be heard.

## 0.35.6
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.35.5
* **Fixed: the radar page is never wider than the screen** (library anim 0.8.2): zoomed in a long way (10 to 14 columns) the radar of 23 columns wrapped and the page was eaten ("ugr"); it narrows to the screen now.

## 0.35.4
* **Fixed: the status line of the scan picture is no longer cut at half of the screen** (library anim 0.8.1): `cnf upgrade` showed "urg", the hint of the WiFi radar "turn slow". More of it shows, the bar only takes what is left.

## 0.35.3
* The tick of the radar follows the speed setting of the app (`cmf set speed N`, library anim 0.8.0).

## 0.35.2
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.35.1
* Added: a quiet `radar_tick` sound once a turn of the radar while a scan picture is on the screen (in the app cmf).

## 0.35.0 (2026-12-15)
* **Changed: the question of an install or an update has the page that prepares the satellite** (the panels unfold, the dish turns, the beam is laid, then READY: press y; the list stays under it); the radar of `cnf search` has a dot only for what was found (one result = one dot); any scene of the library anim can be the look of a download (`CNF_LOOK=rocket`). Libraries anim 0.7.1, cgate 0.5.1.

## 0.34.2 (2026-12-15)
* **Removed: the sound at the start of a scan** (`radar_sweep`): the owner said it sounds like music played backwards. The end of a scan keeps its `radar_ping`.

## 0.34.1 (2026-12-15)
* Docs: README describes the animations, the colours of the radar, `CNF_LOOK`, the sounds, `pack/status.txt` and `cnf prepare`.

## 0.34.0 (2026-12-15)
* **Changed: a download has its own animation, not the radar** (owner): **satellite** by default (a communication satellite sends packets down a beam to a ground station, the tank fills with the percent), or **wave** (a wave with water that rises), or **stream** (blocks of data through a pipe into a tank): `CNF_LOOK=wave cnf install clang`; `CNF_LOOK=radar` is the old combo, `none` only the bars. The radar stays for the scans (search, scanup, update). The line of the total is cut to the screen. Libraries anim 0.5.0, cgate 0.5.0.

## 0.33.0 (2026-12-15)
* **Fixed: the radar frames piled up on a phone** (the owner: `cnf search` printed the radar again and again): the status line was wider than the screen, it wrapped, the picture became one line taller than counted and every frame landed lower. Every line of every picture is cut to the width of the screen now (library anim 0.4.2, `scanup_fit`); tested on screens 36, 50 and 80 wide.
* **Added: the map has every tool on it, in its colour** (owner): while `cnf search` and `cnf scanup` look, each tool is a dot (green: new, red: bug or obsolete, white: normal); a hit is told in the log under the radar. A key of the colours is written at the end.
* Added: `cmsh` completes the commands and flags of every tool that cnf installed (from `--words`, else from its help page).

## 0.32.0 (2026-12-15)
* **Added: the colours of the radar mean something** (owner): **green = new, red = stuck, obsolete or with a bug, white = normal** (yellow: an older version is installed). The state comes from `pack/status.txt` (`NAME|new|EXPIRY|text`, `NAME|bug|text`, `NAME|dead|text`) and from the description of the tool (one that begins with "Old name", "Moved to" or "(" is obsolete by itself). **`cnf search` and `cnf scanup` show it with the result**: `NEW`, `BUG: text` or `OLD: text` under the tool.
* **Changed: the radar has a sound in the app**: `radar_sweep` at the start of a scan, `radar_ping` (a real ping with echoes) at its end.
* **Fixed: a download left lines on the screen** (the block of four lines became one line; the rest stayed and the next text was written over it): every frame clears what is below it (library cgate 0.4.1).
* **Removed: the old tool name `simu86`** from the list (use `simucli`).

## 0.31.0 (2026-12-15)
* **Changed: the download of one or two files shows the block of four lines** (File / bar / Downloaded / Speed) of the library cgate 0.4.0; the install of many files still has a line each (and the scene combo).

## 0.30.0 (2026-12-15)
* **Added: sounds from the library `animsfx`** (owner: "if the check finds a file, there is a sound"): in the app cmf `cnf search` plays **target_acquired** at the first thing it finds and **radar_ping** when a scan ends (`cnf scanup`, `cnf search`, the scan of `cnf update` and its question); on a plain terminal the end rings the bell as before. Tested with a pretend app (the requests `play ...target_acquired.wav` and `play ...radar_ping.wav` arrive). The old copy of the library exapi (`exapi.j`, never used) is gone: the library of the language is used.

## 0.29.1 (2026-12-15)
* **Fixed: `cnf search` had no radar in most forms** (only for a word that is not the name of a group): every form scans now (`cnf search`, `cnf search media`, `cnf search WORD`), a green dot for each entry that fits. **Added: after the scan one line says what it found** (`the scan found 2 of 77: netscan, airc`), then the list with the descriptions.

## 0.29.0 (2026-12-15)
* **Changed: `cnf update` keeps the radar spinning while it asks** (owner): the scan is done, a ting sounds, the radar goes on sweeping with the list of the older tools under it and the question `install N update(s)? [y/n]` below it; `y` installs, `n` / Esc / Enter does not; then the radar stops and the list and the answer stay on the screen. Without a terminal or with `-y` it is the plain question as before.
* **Fixed: the radar blinked** (every frame was cleared before it was drawn): a frame is now written over the last one, line by line, so nothing is cleared between frames.

## 0.28.0 (2026-12-15)
* **Changed: `cnf search WORD` has the SAME animation as `cnf scanup`** (the radar, a dot for each tool, the status and the log under it: the entries that fit are the log); when it ends the picture goes, a **"ting"** sounds and the result is written. `cnf scanup` and the look of `cnf update` end with the same ting (the bell of the terminal: the app cmf plays a tone, `cmf set bell off` for none).
* **Removed: `cnf install list`** (owner): it says to use `cnf scanup` (everything: installed, the newest, older) or `cnf search WORD` (find one), and exits 2.

## 0.27.0 (2026-12-15)
* **Changed: the install of a package is PARALLEL** (owner: "the install takes very long, clang with everything it needs, all of it, at the same time"): `cnf install clang` works out the whole closure (what it needs, in the order of the dependencies), fetches all the archives together (the scene combo), then up to 4 packages are checked, unpacked and recorded at the same time (a child process each; the files of two packages do not meet, every package is in place at the end); the spinner says how many are left, each package is told when it is in place. `cnf prepare` does the same for the system libraries. Measured: libcurl with its 7 dependencies in 22 s. A package that fails is told and the others go on; the exit code is 1.

## 0.26.0 (2026-12-15)
* **Added: the install of a package (`cnf install clang`) has the scene combo and a spinner**: first what it needs is worked out and all the archives come together (the radar of the library anim over the bars, a dot for each archive: grey waiting, yellow coming, green done; the name of the package on its bar); then each package is put in place with the spinner `unpacking NAME` (a big one takes a while). The update of packages (`cnf update`) fetches the new archives together the same way. Before, a package had no bar at all.

## 0.25.1 (2026-12-15)
* **Fixed: `cnf install NAME` of ONE tool crashed** (`panic: the String is null at pic_dot`): the picture of the install (0.23.0) was only started for several tools. The strings of the picture are set before they are read, and a test installs one tool from a local fixture (it fails without the fix).

## 0.25.0 (2026-12-15)
* **Added: the scene "combo" in the install of an update**: the radar of the library anim sweeps over the download bars, a dot for each tool (grey waiting, yellow coming, green done); the order is now **radar** (looks at the tools, lists the older ones) -> the question -> **combo** (the radar over the **bars**) -> `installed X`. The four names of the animations (radar, bars, spin, combo) are in `docs/anim.md` of Jcmp-libs. Library cgate 0.3.0, anim 0.3.1.

## 0.24.0 (2026-12-15)
* **Changed: `cnf update` looks first, then asks, then installs**, like `cnf scanup`: the animation named **scanup** (library anim 0.3.0) looks at the tools one by one (a radar, a dot for each: green the newest, yellow older, the status and the log under it); when it ends the older ones stay listed (`nc: 0.1.2 -> 0.1.3`), then `install N update(s)? [y/n]`, then the files come together with their bars. `cnf scanup` uses the same picture.
* **Fixed: the download bars** (library cgate 0.2.2): the name on a bar is the name of the tool (it was a number), and a line fits a narrow screen (it wrapped on a phone and broke the redraw).

## 0.23.1 (2026-12-15)
* **Added: `cnf update` has a picture**: the radar with a yellow dot for every tool that is older, which turns green when it is up to date, and the word `updating` before the name that is next.

## 0.23.0 (2026-12-15)
* **Added: the install has a picture** (library anim, like `cnf scanup`): when several tools or libraries are installed, a radar sweeps between the items, a green dot for each one in place, a bar and the name that is next; it is taken away before each line of the install, so those stay. **`cnf search WORD` has one too**: the radar looks through the list, a green dot for each entry that fits, the count of what was found; then the result. On a terminal only (not on a pipe, not with NO_COLOR).

## 0.22.1 (2026-12-15)
* **Changed: `cnf scanup` has a radar in colour with a dot for every tool** (green: installed and the newest, yellow: older, grey: not installed; the place of a dot follows from the name, so it is the same on every run). Library anim 0.2.0.

## 0.22.0 (2026-12-15)
* **Changed: several downloads come at the same time** with the library `cgate` (`Cgate::get_many`, 4 at a time, a bar for each file and one for the whole): `cnf install A B C ...` and `cnf install --all` (the programs and their checksums), and `cnf prepare` (the archives of the system libraries with what they need). The install code is the same: it finds the files waiting in `.pre` (`fetchmany.j`); a file that failed to come is fetched again by the install itself, which says what is wrong. A single download is as before.

## 0.21.3 (2026-12-15)
* **Changed: `cnf prepare` brings the system libraries only** (owner: "not the libraries of the language: the app is not tied to a language"). The libraries of the language stay the job of `jex lib install NAME`; `pack/prepare.txt` is gone. `cnf prepare -q` is quiet when all is there.

## 0.21.2 (2026-12-15)
* **Added: the system libraries, like the base of dnf**: `pack/base.txt` lists packages of cnf-pkg (ca-certificates openssl libcurl libnghttp2 libssh2 c-ares zlib libbz2 liblzma zstd libiconv libexpat libxml2 pcre2 libsqlite ncurses readline libffi libcrypt libandroid-*); `cnf prepare` brings the ones that are not there and updates every installed package that has a newer version (quiet). The app runs it at the first start and then once a day.
* **Changed: `cnf install` with nothing after it says what the common tools say** (`cnf: install: missing operand`, `Try 'cnf help install' for more information.`, exit 2); `cnf list` with nothing says `nothing is installed` (no `.jc` hint, and not after a list of tools).

## 0.21.1 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.21.0 (2026-12-15)
* **Added: `cnf scanup`**: looks at every tool of the list (installed or not, the newest or older). On a terminal a radar sweeps while it looks and the last lines of the log flow below it, drawn in place; at the end the result stays to scroll. Not on a terminal: only the result. Uses the library `anim`.
* **Changed: the index of the app is `app/cmf.txt`** (`app/exshell.txt` is written beside it for the older clients).
* **Fixed: release.sh builds the program before it packs it** (it could pack an older build).

## 0.20.0 (2026-12-14)
* **Fixed: a known command without what it needs (`cnf install`) shows its own page and exits 2** (it said "did you mean install").
* **Added: `cnf --words`** (design 46): the commands, what their words are and the flags, one line each (`cmd`, `arg`, `flag`), for the shell and the guess.
* **Changed: the bar of a download is drawn by the library `cgate`** (`Cgate::get`: the name of the tool, a bar, percent, size, speed, time left), because the language no longer has a bar (compiler 1.2.49.5). Without it a `cnf` built by the new compiler would download without any bar. The build needs the library (`J2K_PATH`, default `~/Jcmp-libs/libs`).
* **Changed: the settings of the app are `cmf set KEY VALUE` now** (cmsh 0.2.0); `cnf setting` / `cnf set` still work for three releases and say so on the error output.
* **Fixed: stale names.** `cnf restart` sent people to `jsh 0.15.7` (it says `cmsh 0.1.4 or newer: cnf upgrade cmsh` now); `cnf doctor` looked for `jsh` and `jurl` (it looks for `cmsh` and `cgate`); `cnf checkup` listed `cmsh` and `cgate` twice.
* Not yet: the Fedora-style total of several packages (`[2/5]`, the whole bar, Verifying / Installing steps): the downloads of one command are still one after the other.

## 0.19.0 (2026-12-14)
* **Added: `cnf install --all`** (`-a`): every tool of the list that is not here yet (not the old names); it lists them and asks first (-y does not ask). The word `all` is not a tool any more (it was `update`): `cnf install all` says to use the flag (exit 2).
* **Changed: the guess of a wrong word is exact** (`did you mean`): two letters swapped is one change, a key next to the right one costs half, a name that starts with the typed word comes first (`inst` -> install), the length of the word sets how many changes are allowed, the best name is first and a much worse one is not named. A test of 25 typos (24 first guesses must be right; they are 25 of 25).
* **Changed: the old name `ex` is gone** (the owner: use cnf fully). cnf no longer makes or keeps a copy named ex; a file named ex beside cnf is taken away at the first run (with its mark), with one line. `ex` is not released any more (no ex entry in tools.txt). The app does not ship it, the other tools call `cnf`.

## 0.18.1 (2026-12-14)
* **Changed:** `cnf install` says `installed NAME VERSION` and no longer says where (the owner: only that it is installed).

## 0.18.0 (2026-12-14)
* **Changed: `ex` is now `cnf`** (the folder is tools/cnf; the messages, the help pages and the documents say cnf; the log of what was done is `.cnf-history` now). The old name `ex` keeps working for three releases: the same program is released as `ex` too; started under that name it says so and puts a copy named `cnf` beside itself (`ex update` brings it, `cnf update` updates both).

* **Added:** `ex diroot` (the name `cnf diroot` later): everything in the root `/`, what each thing is, how many items, and where the drives `h:` and `0:` point into it.
* **Added:** `ex cpk pack | list | verify | extract`: the package file `.cpk` of Chemora OS (design 45: one file, a table of files with the SHA-256 of each, a check sum at the end, no script inside; a path with `..` is refused). The format is version 1, not compressed. `ex install` does not read `.cpk` yet.

## 0.17.0 (2026-12-14)
* **Added:** `ex history` (what ex did: install, upgrade, unstall of tools, in `.ex-history` next to ex) and `ex history undo` (an install is unstalled, an unstall is installed again; an upgrade is told, not undone yet).
* **Added:** `ex clean all` (the leftovers: stopped downloads, cached lists; asks first), `ex autoremove` (markers of tools that are gone), `ex verify [NAME]` (SHA-256 of the installed tools against the sums of their release), `ex repo` (where the files come from). Help pages, word list, tests.
* **Added:** `ex checkup [NAME]` (a step towards `cnf`): only looks at what has a newer version, changes nothing (the same as `ex upgrade -n`); help page and word list.

## 0.16.14 (2026-12-13)
* **Changed:** `ex install NAME` shows what it found (name and what it is) BEFORE it asks y/n, so nobody answers y to a name that is not what they meant. A name that is not found is still told at once, without a question.

## 0.16.13 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.16.12 (2026-12-09)
* **Fixed:** `ex install NAME` asked `install NAME? [y/n]` before it knew that NAME exists. It now looks the name up first (the list of tools, then the packages): a name that is neither is told at once (`ex: there is no tool or package 'NAME'; did you mean ...`) and nobody is asked; with several names the known ones are asked about and the unknown ones are told. Test with a pty.

## 0.16.11 (2026-12-09)
* **Fixed:** `ex install NAME` for a name that is neither a tool nor a package said two errors ("there is nothing called" and "there is no tool or package"); now one line, with `did you mean` when there is a near name.

## 0.16.10 (2026-12-07)
* **Fixed:** `ex update` no longer asks the server about a tool that is only an old name (`jearlink`, "the old name of exlink"), so the `HTTP 404 ... LATEST` line is gone. When the newest version of a tool still cannot be read, `ex update` does not print the error in the middle of the list: the end says `fail: could not read the newest version of:` with each name and the reason.

## 0.16.9
* **Fixed:** `ex update` / `ex install` with several tools: a tool that cannot be fetched (its release is not there, a wrong checksum) does not stop the others, and the helpers of the compiler (the command `jex`) are made when the compiler was installed even if another tool failed. The end says which tools were not done: `ex: not installed: NAME ...` (the exit code is 1). A test with a pretend mirror.
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.16.8
* **Changed:** the addresses of the repository are `C2k-studio` now (the organisation was renamed); the old ones still lead to the same place.

## 0.16.7
* **Changed:** the messages of the downloads start with `ex:` (they said `jget:`); `jget` is gone, `jurl` is the downloader.

## 0.16.6
* **Added:** `ex` alone now says what to do first, as `pkg` does: the basic words (`search`, `install`, `list`, `update`, `unstall`, `tools`, `doctor`) and how to see and change the settings; `ex help` is still the whole list.
* **Added:** `ex setting KEY` shows one setting, `ex setting KEY VALUE` changes it, `ex setting list` shows every key (with `ex setting` alone the screen of the settings): one word for all of it.
* **Changed:** `ex` alone in the app no longer opens the screen of the settings (that is `ex setting` now).

## 0.16.5
* **Added:** `ex tools` shows the tools in groups (basics, code, net, media, games, security, learn); `ex tools net` shows one group; `ex search net` finds the tools of a group too. The group is the third part of a line of `tools.txt`.
* **Added:** `ex help` ends with examples; a word that is near a command is guessed (`ex instal`: did you mean: install).
* **Added:** `ex pkg list`, `ex search` and `ex install` tell the size of a package from the index (the file to fetch, and what it takes on the disk) before it is fetched.

## 0.16.4
* **Removed:** `ex play | pause | resume | stop`: films and songs are `jvp4 play FILE`.
* **Added:** `ex words`: the words of `ex`, one on a line (jsh asks for them).

## 0.16.3
* **Added:** `ex popup [COMMAND]`: a new session in a window that floats over the terminal (exshell 0.1.114 or newer).

## 0.16.2
* **Fixed:** files with long names (more than 100 letters, or not ASCII) in a package were written under a cut name: `npm` of the package nodejs stopped with `Cannot find module 'npm-bundled'`. Install the package again: `ex unstall nodejs` then `ex install nodejs`.

## 0.16.1
* **Changed:** the messages name `jex install NAME`.

## 0.16.0
* **Removed:** the old name `jcmp`: `ex install jexcmp` no longer makes the link, and takes away an old `jcmp` program or link (`ex update` does too). `ex install jcmp` installs jexcmp. An install that only has `jcmp` becomes jexcmp with `ex update`.
* **Fixed:** `main.jex:0:0: error: the library of jcmp was not found`: unstalling the old name removed the folder `Library` that jexcmp uses. Now only `ex unstall jexcmp` removes it, and `ex install jexcmp` / `ex update` fetch it again when it is missing (`ex doctor` says so).

## 0.15.9
* **Removed:** the root system of ex (`ex root`, the root line of `ex doctor`, the password file check): the owner cut root out.

## 0.15.8
* **Changed:** `ex install`, `ex update` and `ex unstall` no longer ask for root, even when a root password exists. Root is only a backup (`root` in the shell stays for what needs it).

## 0.15.7
* **Changed:** `ex tools` is short now: one short line for each tool (50 lines, not 97) and the programs are one line that points to `ex pkg list`; `ex search WORD` still shows the whole text.
* **Added:** `ex install jexcmp` also makes the short name `jexc` (a link), next to `jcmp`.
* **Changed:** `ex install jexcmp` installs the compiler, its standard library (it is inside the compiler) and the command `jex`; it no longer downloads every library of the index (a library you need later: `jex lib install NAME`; the compiler says so when an import is missing).

## 0.15.6
* **Added:** `EX_DEBUG=1 ex update` also says each package it looks at (the crash of `ex update` in the app is in the packages step: this finds the package).

## 0.15.5
* **Added:** `ex doctor` looks at more: the compiler (jexcmp or jcmp), every installed tool against its newest version, root (is there a password), the libraries that were downloaded, and the memory and the swap (a full phone is slow for everything). A missing base tool counts as something to do (it said "all is well" without jsh).
* **Fixed:** `ex lib install` and `ex lib remove` took only the first name (`ex lib install png sprite tilemap` installed png only).

## 0.15.4
* **Added:** `EX_DEBUG=1 ex update` says which step it is in (tools, packages, app): to find where a crash is.

## 0.15.3
* **Fixed:** `ex update` said "0.15.8 -> 0.15.9" and then installed 0.15.8 again: the list of what is newer and the install read the newest version from two different files, and the cache of GitHub could answer one of them with an old copy. Now both use versions.txt, and the requests to GitHub carry a made up question (?t=...) so no old copy comes back.

## 0.15.2
* **Added:** `ex unstall NAME` takes the roots of the tool too: its settings, data and cache (`~/.config/NAME`, `~/.local/share/NAME`, `~/.cache/NAME`). At a terminal the places are shown and asked about; `ex unstall -y NAME` deletes them without asking; with no terminal and no -y they stay.

## 0.15.1
* **Changed:** root is the root of the shell (`root` in jsh, one password for the system): `ex root set` and the second password of 0.15.0 are gone; install, update and remove need root once the root password exists (JC_ROOT=1, which jsh sets).

## 0.15.0
* **Added:** `ex root`: an admin passphrase (`ex root set`, `ex root`, `off`, `status`, `remove`). With one set, install, update and remove ask for it (at a terminal only); without one nothing changes. Stored as a salted hash (20000 rounds of SHA-256) in `~/.config/ex/root`, readable by you only.

## 0.14.5
* **Added:** `ex install list` shows the programs too (python, clang, git ...), and marks what is installed in both lists.
* **Changed:** `ex install NAME` checks first: what is installed already is only told (with its version) and not fetched again; `ex update NAME` is the way to a newer one.

## 0.14.4
* **Changed:** `ex install jexcmp` installs the program `jexcmp` (it installed `jcmp`); the old name `jcmp` stays as a link next to it.

## 0.14.3
* **Added:** `ex restart` (done by the shell): after an update the new versions are used; `ex update` says so.
* **Fixed:** none.

## 0.14.2
* **Added:** none.
* **Fixed:** installing a package (for example `ncurses`) wrote through a link in `bin` and destroyed `jbox` (`dir`, `cut`, `tree` then showed the help of `clear`). `ex update` puts a destroyed `jbox` back.

## 0.14.1
* **Added:** `ex install mascot` turns the mascot of the app on (it is off in a new app).
* **Fixed:** none.

## 0.14.0
* **Added:** `install`, `update` and `unstall` ask `[y/n]` first at a terminal; `-y` does not ask (a script is not asked).
* **Added:** `ex update NAME...` updates only those (a tool, a package or `app`).
* **Added:** `ex unstall mascot` turns the mascot of the app off.
* **Fixed:** `ex update NAME` also updated everything else.

## 0.13.0
* **Added:** the commands that ask the app: `toast notify copy paste vibrate torch battery open share send pick apk apps launch call play pause resume stop tab exit api` (exshell 0.1.89 or newer; the same as the library `exapi`).
* **Fixed:** none.
* **Removed:** the old name `jc` is no longer released; the tools that were taken out are no longer linked.

## 0.12.0
* **Changed:** the editor is `fcode` in `ex doctor` (it was `coderin`).
* **Fixed:** none.

## 0.11.0
* **Changed:** `ex update` updates everything with one command: the tools, the programs and, in exshell, the app (the patch is fetched and Android asks you to tap Update); `ex update -n` only says what is newer.
* **Fixed:** none.

## 0.10.0
* **Added:** `ex unstall`, `ex search`, `ex list` work for packages too; a package installed now has its links and scripts pointed at the real folder (the packages were built for the folder of another app: `ssh`, `dropbearkey` and others were broken links).
* **Changed:** one set of words for tools and packages: `ex install`, `ex unstall`, `ex search`, `ex tools` (both lists), `ex list` (all that is installed). `ex pkg ...` still works.
* **Fixed:** `ex pkg install authj` said "no package named authj" for a tool; `ex install jexcmp`, `ex pack install` and `jex update` took the word `install` for a name; installing what is there already said nothing.

## 0.9.0
* **Changed:** `ex app update` downloads only a patch (what differs from the installed app) and makes the new APK from the app on the phone; the whole file is fetched only when there is no patch or it does not fit. Android still asks to tap Update.
* **Fixed:** none.

## 0.8.0
* **Added:** `ex app` and `ex app update`: the app of exshell updates itself (the new APK is downloaded, its SHA-256 checked, and the installer of Android opens); `ex update` says when a newer app is there. `ex doctor`: the network, the versions of the main tools and of the app, the storage and the free space, with what to do.
* **Fixed:** none.

## 0.7.0
* **Changed:** `ex` is one program now. It was two: the `ex` of the app (the settings) and `jc` (the tools), which the app kept under the name `expkg`. `jc` is the old name of the same program and stays for two releases.
* **Added:** `ex search WORD`, `ex remove NAME`, `ex awake on|off`; the help is in the standard look (lines of at most 38 characters).
* **Fixed:** in the app `ex update` downloaded a new package tool as `jc` while the app kept running the old copy `expkg`, so the app never got the new tool. `ex update` now replaces `ex` itself.
