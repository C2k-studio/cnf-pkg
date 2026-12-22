# News

[ภาษาไทย](th/NEWS.md)

## 2026-12-21
* **`cnf` 0.35.25 and `cgate` 0.6.11: no radar.** The radar, its spinner and its sounds are gone (owner: "only the [ ] bar"): a download shows only the bars; `cnf install`, `update`, `scanup` and `search` write their lines. The question `[y/n]` stays, in red, and one key answers it.
* **`simucli` 0.6.18:** more x86-64 programs run right: the **threads** of a Linux program (`clone`, `futex`), the **network** (sockets for Linux programs and WinSock for Windows programs), `execve` of a program of the machine, more system calls, the SSSE3 instructions, and a null pointer is a fault. Of the sample of the test kit: Linux 57 of 58 programs pass (before 51), Windows 52 of 57 (before 47). Still to do: signals, protected pages, `CreateProcessW`, the long computations (speed).
* **`simucli` 0.6.17:** one set of commands for every kind of program (`/load` finds out what the file is from its content): a **PC boot sector or a boot CD loads at the prompt** (`/regs`, `/step`, `/break`, `/run`, `/reset`, `/info`, `/map` work on it); a command that a kind cannot do answers `not for this kind (...)`; the Windows layer and the x86-64 core no longer know each other; the files are named after their part (`simu-arm64.j`, `simu-x86.j` ...). Tested: the whole safety net passes (13 of 13), the speed is not lower than 0.6.16. Known: some programs of the x86 test kit still give another output (being fixed).
* **`jgit` is removed** (owner's decision): use the real `git` (`cnf install git`). The folder, `install-jgit.sh`, the lines of `tools.txt` and `versions.txt`, the row of the README and the entry of the pack `dev` are gone; its old releases stay on GitHub. A `jgit` that is installed keeps working but `cnf update` no longer looks for a newer one. The list of tools in the README and in `tools.txt` is in the order of the letters a-z; the README now lists `cnf`, `cmsize`, `compass`, `discli`, `fedcpk`, `jsh`, `redev` and `task`, and no longer `ex`, `imgj`, `jrawser`, `jx86`, `netscan` and `top` (no such tool).
* **`simucli` 0.6.16** (`cnf install simucli`; 0.6.14 and 0.6.15 came earlier today): the source is split into one folder for each part (the ARM64 core, the x86-64 core and the PC, the Windows layer, the machine profiles, the terminal front end) and the layers have a check (`tools/check_layers.py`); `machine list`, `machine info NAME` and `machine use NAME` read the profiles of `machine/*.machine`; a Host lets the engine be separate from the front end. **Correction:** earlier texts said that simucli runs ARM32; there is no ARM32 core yet (planned), so the pages now say ARM64 and x86-64. The full list is in the [changelog](../tools/simucli/CHANGELOG.md).
* **`cnf` 0.35.24:** a tool is taken from the repository of its owner (`sources.txt`; `cnf install NAME --repo OWNER/REPO`), the release is read from the repository and checked with the `SHA256SUMS` of that release, and `cnf history` says where each step came from; the picture of the radar no longer stays on the screen after `cnf update` (every frame is drawn from the top and the cursor rests at the top).
* **Jexcmp 1.2.49.9** is out (a function that is only lent a pointer cannot free it: warning `-Wown`); the x86-64 test kit of 1.2.49.8 is a file of its release.

## 2026-12-19
* **New tools (released):** `authcli` 0.1.0 (was `authj`: keys, tokens and two-step codes in one locked vault, in the style of `gh`: `auth login`, `add` with a paste box, `edit`, `history`, `sync` to GitHub or Supabase), `data` 0.1.0 (CSV and JSON tables in the terminal), `sci` 0.1.0 (calculator with units, `convert`, `const`, `base`, `stats`), and `format`, `lint`, `config` 0.1.0 (they were part of `jex`; `jex` is now only the library manager).
* **`task` 0.6.x:** `task mem`, `cpu`, `power`, `thermal`, `uptime`, `disk` (the last four ask the app cmf); the live screen is smooth (one write for a frame) and its charts are right. **`jpty` 0.1.6:** Ctrl-C pressed again and again ends a program that does not stop (the third press INT, the fifth TERM, the seventh KILL).
* **`cnf` 0.35.20:** `cnf install nginx` (and lua, sqlite, bash) builds from a recipe on the phone, with the number of jobs, the logs of a failure, a source cache and a self test; the lesson is [BUILD-A-PACKAGE](BUILD-A-PACKAGE.md).
* **Sources, not released yet:** `trace` 0.1.0 (every system call of a program, with `--summary`, `--filter`, `--json`, follows processes and threads), `prof` 0.1.0 (which functions use the time: a sampling profiler, ELF symbols or the `-xmap` file of jexcmp), `task service` (the programs that run on their own), `data join`, `authcli sync test` and `--signup` (an easier way to Supabase), and in `cnf` one radar from the question to the download with the log under it; on a screen with fewer than 26 lines there is no radar any more (it left a trail of pictures).

## 2026-12-09
* **`simucli` 0.5.0 (was `simu86`):** the tool is renamed (`cnf install simucli`; the command `simu86` still works for a few releases) and it now runs ARM64, ARM32 and x86-64 machines; the ARM64 `virt` machine is closer to QEMU (the PL011 serial port, a GICv2 interrupt controller with the timer). Source and releases: [github.com/C2k-studio/simu-cpu](https://github.com/C2k-studio/simu-cpu).
* **New tools:** `redev` 0.1.1 (apply to register a tool of yours: a form in the terminal; see [REGISTER.md](../REGISTER.md)), `discli` 0.1.0 (a draft: send, read, watch, a bot for Discord; not yet in the list of tools).
* **`jbox` 0.17.5:** `ln -sf` replaces an old link (`cnf update jexcmp` no longer ends with `ln: cannot make jexc`). **`ex` 0.16.11:** one error line, with `did you mean`, for a name that is not a tool.
* **Removed:** the tool `mulap`.
* **jexcmp 1.2.48.0:** can be installed on Linux x86-64 (`install.sh` takes `jcmp-linux-x86_64`): see [INSTALL-x86_64](https://github.com/C2k-studio/Jexcmp/blob/main/docs/INSTALL-x86_64.md).
* **Registration of tools of other repositories:** [REGISTER.md](../REGISTER.md) (the rules, the form, the five checks) and the standard of the work [WORK-STANDARD](WORK-STANDARD.md).

## 2026-12-05 (sources; some not yet released)
* **`drago` 0.3.0:** `drago disasm` — an ARM64 (AArch64) disassembler, checked word for word against `jexcmp -mc` on a real compiled program.
* **`fcode` 0.9.3:** colours and completes the words `jexcmp -words` says, fresh at every build, instead of a hand-kept list; a sideways swipe (or tilt wheel) scrolls a line wider than the screen.
* **`airc` 0.1.0 (follow-up):** `-time` on `scan`, `vuln` and `sim` prints how long it took.
* **`install.sh`:** a real progress bar (percent, size, speed) for the program itself when run at a terminal.

## 2026-12-02
* **fcode 0.9.2:** colours and completes `view<T>` and `move` too (kept in step with the newest words of Jex).
* **fcode 0.9.1 released** (was in dev since 0.8.0): commands by id, tabs, command palette/quick open, replace/comment/move lines, many cursors, a file tree, a recovery copy.
* **New tool `airc` 0.1.0** (replaces `netscan`): `airc scan` (ports), `airc vuln` (web header checks), `airc sim` (a safe load test, private/loopback only).
* **New tool `files` 0.1.0:** `files ls`/`du` with human sizes, `files trash`/`restore` (an undoable delete), `files dup` (find duplicate files).
* **vaken 0.2.0:** reads GLB and glTF (the parts of a scene in their places, the colour of the materials).
* **New tool `vaken` 0.1.0:** look at 3D models (OBJ, STL, PLY) in a window of cmf; a finger turns the model, two fingers zoom, `w` wire.
* **exai 0.4.0:** `exai look PHOTO` tells the colours and the light of a picture (plain code, no model).
* **Release 3:** `mipo` 0.3.0 (`mipo open FILE` serves a file or folder and opens it; the log: `--log FILE`, `mipo log`, `-v`, with the requests the page makes itself), `authj` 0.4.0 (**sync of the locked vault to a private repository of GitHub**, `authj export` / `import`; [how](../tools/authj/README.md)), `jsh` 0.16.6 (a message of the app that arrives at the prompt is dropped, not typed).
* **Release 2026-12-02 (2):** `mipo` 0.2.0 (`download`, `ip`, `route`, `ssh`, `scp`, `forget`), `ex` 0.16.5 (`cnf tools` in groups, the size of a package before it is fetched, a guess for a wrong word, examples in `cnf help`), `jsh` 0.16.5 (`$$`, `$PPID`, `$!`, drives and examples in `help`, `kill` with a word that is not a number says so), and examples in `--help` of fcode 0.9.1, jgit 0.5.2, jene 0.2.2, ascode 0.7.1, multi 0.1.1, jbox 0.17.1, makej 0.12.3, simu86 0.2.3.
* **New tools (2026-12-02):** `mipo` (the net side: a page in a window, get / post / inspect / scan, serve a folder; who is [Mipo](MIPO.md)), `image` (look at pictures and PDF pages; it was `imgj`), `todo`, `note`. **cam 0.3.2:** `-popup` / `--full`. **jsh 0.16.4:** paths coloured (file light green, not found light red), the words of `ex`. **Package `rust` 1.100.1** (rustc, cargo, rustdoc: `cnf install rust`). Which parts need the newer cmf (0.1.128, not released yet): the web window of `mipo open`, PDF and more kinds in `image`, the window of `cam -popup`.

## 2026-12-01
* **jvp4 0.2.0 and ex 0.16.4:** films and songs are `jvp4 play FILE` (`jvp4 pause`, `resume`, `stop`); `ex play` is gone. The film window with a time bar comes with cmf 0.1.119 (not released yet; cmf 0.1.114 plays only the sound).
* **Claude Code opens in cmf without proot.** [How](CLAUDE-CODE.md) (with a `CLAUDE.md` that tells it where it is). Reached: the login screen; a full working session is not checked yet.
* **New package `bash` 5.2.37**, built from the source of GNU bash.
* **jsh 0.16.2:** scripts that begin with `#!/usr/bin/env NAME` start (programs installed with npm).
* **ascode 0.6.2:** the provider `claudecode` finds Claude Code installed with npm.
* **simu86 0.2.2:** fixed: a kernel in the RAM of the machine stopped at its first use of the heap.
* **cmf 0.1.114: floating sessions.** `cnf popup COMMAND` (ex 0.16.3) or the menu: terminals in windows, several at once. A game with `-popup` no longer makes the terminal behind black (gamelib 0.3.3).
* **cmf 0.1.112: pictures.** A screen window over the terminal for games and pictures (move, hide into an edge, resize, the `▣` button). Games with `<gamelib>` 0.3.2: `./game -popup`.
* **ascode 0.7.0:** `claudecode` and `ascode login` are taken out: run `claude` itself.
* **cmf 0.1.111:** a frame is painted only when it is whole: against flashing (Claude Code: also `export TERM_PROGRAM=contour`).
* **simu86 0.2.1, ascode 0.6.3:** fixed: moving the cursor in the typed line made letters disappear.
* **ex 0.16.2:** fixed: some files of packages had names cut short (npm did not start). Run `cnf update`.
* **Jexcmp 1.2.41.14:** `return [a, b];` makes a new array.
* **simu86 0.2.0:** a simulator of ARM64 to run and look inside programs and small kernels ([its page](https://github.com/C2k-studio/simu-cpu)).

Problems: **jaomiwai@gmail.com** or **xinhe1212@gmail.com** ([what to send](ERRORS.md#report-a-problem)).
