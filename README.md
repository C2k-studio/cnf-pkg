<p align="center"><img src="docs/banner.svg" alt="cnf-pkg" width="100%"></p>

# cnf-pkg

> **Learn:** every lesson of the project is on one page, [the learn hub](https://github.com/C2k-studio/Jexcmp/blob/main/docs/LEARN_HUB.md) (one section for each part: the language, the machine and the kernel, the libraries, the tools and the app) · [ศูนย์สารบัญภาษาไทย](https://github.com/C2k-studio/Jexcmp/blob/main/docs/LEARN_HUB.th.md) · [the teaching map](https://github.com/C2k-studio/Jexcmp/blob/main/docs/learn/MAP.md)

**How to build a tool: [docs/BUILD.md](docs/BUILD.md).**

Tools for the [Jex language](https://github.com/C2k-studio/Jexcmp) and its compiler `jexcmp`, written in Jex. Each tool is one program (one file) for Linux ARM64 (Termux, the **Jaric app**, a Linux machine). Together with the app they are **Jaric OS in its console mode**: a shell, packages, an editor, a player, a build tool, and a protocol that lets programs ask the system for pictures, sound and settings.

The app cmf can be asked for things of the phone (notes, notifications, windows, pages, pictures, sound): [the app API](docs/API.md) ([ไทย](docs/th/API.md)).

**Mipo (มิโปะ)** is a character of the project, in the future its mascot, who works on the net side (the web and the servers); the tool `mipo` is Mipo's work: [who is Mipo](docs/MIPO.md) ([ไทย](docs/th/MIPO.md)).

| tool | what it does |
|---|---|
| [afengine](tools/afengine/README.md) | films and songs: `afengine play FILE` in cmf; `afengine info FILE` reads mp4 / mov (own decoders come step by step) |
| [afsicli](tools/afsicli/README.md) | scan your music folder, list and search it, and play from a menu (popup or on the terminal) (MPL-2.0) |
| [airc](tools/airc/README.md) | check a network or web server you own or may test: `scan` ports, `vuln`, `inspect`, `site`, `dns` `tcp` `ip` `ssh` (MPL-2.0) |
| [airn](tools/airn/README.md) | the work of the web: `airn get`, `post`, `serve` a folder, `log`, `download` (MPL-2.0) |
| [alarm](tools/alarm/README.md) | a timer and an alarm clock that goes on in the background |
| [apkj](tools/apkj/README.md) | makes an Android apk from a Jex app without the Android tools |
| [ar](tools/ar/README.md) | make and read .a archives (GNU ar format: r q t x d p, c v) (MPL-2.0) |
| [ascode](tools/ascode/README.md) | a harness for a model (like the claude command): tools, modes ask / read / auto (MPL-2.0) |
| [ask](tools/ask/README.md) | finds the answer in your own documents (no model, no network) |
| [at](tools/at/README.md) | run a command later: in 10 minutes or at a time (MPL-2.0) |
| [authcli](tools/authcli/README.md) | your keys, tokens and two-step codes in one locked vault, like gh auth |
| [authj](tools/authj/README.md) | `authj` makes the codes of two-step logins (TOTP, like Google Authenticator) for GitHub and other sites; the secrets in a vault that a passphrase can lock (MPL-2.0) |
| [bc](tools/bc/README.md) | a calculator language for the command line |
| [beam](tools/beam/README.md) | send a file to a device on the same network (MPL-2.0) |
| [cal](tools/cal/README.md) | a calendar for the terminal (MPL-2.0) |
| [calc](tools/calc/README.md) | a calculator: sums, hex / binary / octal, `xor and or`, shifts, functions, variables (`calc "0xff xor 0x0f"`) |
| [cam](tools/cam/README.md) | `cam photo` and `cam scan`: the camera of the phone in the terminal of the Jaric app (photos, QR codes) (MPL-2.0) |
| [cgate](tools/cgate/README.md) | download from the web (like curl): `cgate LINK` saves the file and says its name; `-o -O -X -H -d -I -L`, https (MPL-2.0) |
| [cmsh](tools/cmsh/README.md) | the new name of jsh (the shell of Chemora OS): scripts `#!cmsh` and `.cm`, the drive `h:`, the cover CMF. [jsh](tools/jsh/README.md) is kept for three releases. The old text: line editing, ghost text, pipes, redirects, scripts (first line `[#jsh]`, `$1 $#`), aliases, `start PROGRAM` (a new tab), `jaric setting` in sections, `jaric -restart`, `jaric video` (MPL-2.0) |
| [cmsize](tools/cmsize/README.md) | Compress and make archives: cmsize pack |
| [cnf](tools/cnf/README.md) | The package tool and the commands of the system: cnf install, upgrade, checkup, search, history, verify, run, the settings of the app (was ex) |
| [cnflink](tools/cnflink/README.md) | `cnflink -viw -snd -sh -cll -ap -aps -ntf`: links the terminal to the apps and notifications of the phone (was jearlink; MPL-2.0) |
| [column](tools/column/README.md) | lines text up in columns |
| [compass](tools/compass/README.md) | The compass of the phone on a radar: the letters N E S W turn as the phone turns, with the way in words and degrees |
| [config](tools/config/README.md) | show, get or set a setting of the build file (makej) |
| [curl](tools/curl/README.md) | transfer a URL, the common words (forwards to cgate) (MPL-2.0) |
| [data](tools/data/README.md) | tables and numbers in csv, tsv and json files or a pipe |
| [dd](tools/dd/README.md) | copy and convert a file or a device in blocks (GNU dd operands, the records report) (MPL-2.0) |
| [denoise](tools/denoise/README.md) | take wind, hum and hiss out of a recording (MPL-2.0) |
| [dig](tools/dig/README.md) | asks a name server about a name |
| [discli](tools/discli/README.md) | Discord bot commands: send and read messages of a channel, watch it live, run a small reply bot (a bot token; discli login) |
| [drago](tools/drago/README.md) | looks inside binary files |
| [drive](tools/drive/README.md) | new drives: `drive new NAME [PATH]`, `drive remove NAME`, the list of `f:/ 0:/ r:/` and yours (`~/.cmsh_drives`; `~/.jsh_drives` is still read) |
| [du](tools/du/README.md) | says how much room folders and files take |
| [exai](tools/exai/README.md) | small AI on the NPU of the phone: `exai faces photo.jpg` finds faces (MPL-2.0; model YuNet, MIT) |
| [fcode](tools/fcode/README.md) | a text editor for the terminal with Jex colours, extensions and the compiler's errors (MPL-2.0) |
| [fd](tools/fd/README.md) | find files and folders by name: `fd report`, `fd -e pdf`, `fd -t d config` (MPL-2.0) |
| [fedcpk](tools/fedcpk/README.md) | For the person who looks after packages: fedcpk check (is the upstream newer), build, test, new; never publishes |
| [files](tools/files/README.md) | a few things cp/mv/rm do not: human sizes, an undoable trash can, find duplicate files (MPL-2.0) |
| [format](tools/format/README.md) | format Jex code (the formatter of the compiler) |
| [hash](tools/hash/README.md) | makes and checks checksums |
| [image](tools/image/README.md) | look at pictures and PDF pages in a window, and prepare pictures for a game (was imgj) (MPL-2.0) |
| [install](tools/install/README.md) | copy files and set their mode, make folders (GNU install: -m -d -D -t -v -p) (MPL-2.0) |
| [jash](tools/jash/README.md) | the settings of your programs in one file `~/.jash` and the command `jash list / get / set / unset / edit / import / reset` (MPL-2.0) |
| [jbox](tools/jbox/README.md) | about 60 small commands in one program: `dir cat grep sort sed find tree rev paste printf base64 sha256sum ...` (MPL-2.0) |
| [jene](tools/jene/README.md) | make, build and run a game: `jene -c NAME`, `-b`, `-rc` (the game tool of Jexcmp; needs `cnf install jex`) (MPL-2.0) |
| [jex](tools/jex/README.md) | the command of the language: `jex search`, `jex install NAME`, `jex update`, `jex info`, `jex new`, `jex publish` (MPL-2.0) |
| [jexcmp](tools/jexcmp/README.md) | the Jex compiler with its standard libraries |
| [jpty](tools/jpty/README.md) | run a program on a pseudo terminal (for apps and tests) (MPL-2.0) |
| [jsh](tools/jsh/README.md) | (now cmsh; kept for three releases) A small shell for Jex machines: line editing, ghost text, pipes, variables, aliases, scripts |
| [less](tools/less/README.md) | read a long text page by page, with search (MPL-2.0) |
| [lint](tools/lint/README.md) | the warnings and errors of a Jex build, counted; --strict fails on a w |
| [makej](tools/makej/README.md) | the build tool: `makej`, `-j N` (many cores, a bar for each job and each core), `init`, `init -pro`, `init -game`, `init -ai` (a project that trains an AI into a `.jw`), `apk`, `pack` (.jc), `dist`, `targets` |
| [mipo](tools/mipo/README.md) | the browser: `mipo open` a page of the web (a site, localhost, a file or a folder) in a window of cmf; [who is Mipo](docs/MIPO.md) (MPL-2.0) |
| [mixsf](tools/mixsf/README.md) | mix sounds into one: voice and music, volume, ducking, fades (MPL-2.0) |
| [mnt](tools/mnt/README.md) | what is mounted where (MPL-2.0) |
| [mujic](tools/mujic/README.md) | a music player with a typing box and a `/` menu: your songs, free songs to fetch, `/find`, `/import`, `/mv` (sort into folders), synced lyrics, `mujic -session` (own tab) |
| [multi](tools/multi/README.md) | terminal sessions that stay alive in the background |
| [nc](tools/nc/README.md) | talks over a TCP connection |
| [note](tools/note/README.md) | short notes, one text file each (MPL-2.0) |
| [prof](tools/prof/README.md) | shows which functions of a program use the time |
| [python](tools/python/README.md) | Python 3.14 (the official Android ARM64 build) started by a Jex launcher: `python3`, `pip`, ssl, sqlite3 |
| [qrcode](tools/qrcode/README.md) | `qrcode TEXT`: makes a QR code in the terminal or as a PNG picture, and reads one (MPL-2.0) |
| [redev](tools/redev/README.md) | Apply to register a tool of yours (to be a developer of ex): a form, a file, a mail or an issue |
| [rg](tools/rg/README.md) | search for text in code: `rg total`, `rg -e jex total`, `rg -C 2 word` (MPL-2.0) |
| [sci](tools/sci/README.md) | numbers with units, constants and conversions |
| [simucli](tools/simucli/README.md) | run a program on a simulated ARM64 or x86-64 CPU (ARM32 is planned) and look inside: step, registers, memory; boot a bare program on an empty machine (`simucli demo`). It was called simu86 before 0.5.0 (`simu86` still works for a few releases). Source and releases: [github.com/C2k-studio/simu-cpu](https://github.com/C2k-studio/simu-cpu) |
| [speed](tools/speed/README.md) | how fast is the link between two devices (MPL-2.0) |
| [split](tools/split/README.md) | cuts a big file into pieces |
| [tar](tools/tar/README.md) | the common words of tar (forwards to tarj) |
| [tarj](tools/tarj/README.md) | `tarj` makes and opens tar / tar.gz, `gzj` packs one file with gzip |
| [task](tools/task/README.md) | The running programs with charts: task list / watch / info / kill; gauges and sparklines of the cpu and the memory; by cpu, memory, pid or time; a ... |
| [todo](tools/todo/README.md) | a list of things to do in one text file (MPL-2.0) |
| [trace](tools/trace/README.md) | shows every system call a program makes |
| [traceroute](tools/traceroute/README.md) | the way to a host, hop by hop (MPL-2.0) |
| [unzip](tools/unzip/README.md) | the common words of unzip (forwards to zipj) |
| [vaken](tools/vaken/README.md) | look at 3D models (OBJ, STL, PLY, GLB, glTF) in a window: a finger turns, two fingers zoom (MPL-2.0) |
| [view](tools/view/README.md) | look at any file: it opens the right tool for the kind (MPL-2.0) |
| [watch](tools/watch/README.md) | run a command every few seconds on a screen of its own (MPL-2.0) |
| [wget](tools/wget/README.md) | download a file, the common words (forwards to cgate) (MPL-2.0) |
| [whois](tools/whois/README.md) | who owns a domain or an address (MPL-2.0) |
| [xtorch](tools/xtorch/README.md) | small AI models on the phone, all in Jex: `xtorch train / run / chat / install`; the assistant **xaiorin** (`xr`) runs in the background, answers `xr "question"` and can learn from the shell (off by default) |
| [xxd](tools/xxd/README.md) | shows the bytes of a file, and turns such a dump back into bytes |
| [yt-dlp](tools/yt-dlp/README.md) | yt-dlp on that Python, for what you may download (mujic `/get ADDRESS` uses it) |
| [zipj](tools/zipj/README.md) | `zipj` makes zip files, `unj` opens them (a password, `-f`, `-o`) (MPL-2.0) |

## Documents
**News, install, usage, errors, Claude Code (ภาษาไทยด้วย): [docs/](docs/README.md).** Report a problem: jaomiwai@gmail.com or xinhe1212@gmail.com.

## Install

```
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh                 # a menu
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s -- ex makej  # the tools you name
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s -- --all      # every tool
```
Options after `sh -s --`: `--dir DIR` (default `$PREFIX/bin` on Termux, else `~/.local/bin`), `--version X.Y.Z`, `--list`, `--yes`. Every file is checked with its SHA-256. With `ex` installed: `cnf tools`, `cnf install NAME`, `cnf install all` (and it links the second names: `unj`, `gzj`, the commands of jbox). In the Jaric app: `install NAME` in the shell.
Libraries of Jex (`#import <name>`): `jex list`, `jex install gamej` (the game engine), `xtorch` (small neural networks), `deflate` (gzip, CRC-32) and more.

## How it all works (the short picture)

```
 you type -> jsh (the shell) -> a program (fcode, makej, mujic, your own ...)
                 |                      |  text goes to the terminal
                 |                      |  pictures, sound, video, settings: messages  ESC ] 7777 ; ... BEL
              jpty (a pseudo terminal)  v
                 +------------- the Jaric app (Android) ---- screen, speakers, touch, clipboard
```
* **Everything is a program** that reads the keyboard and writes text; the Jaric app draws that text, and also understands small messages (`7777;gfx`, `7777;audio`, `7777;video`, `7777;theme`, ...) so a program can show a picture or play a sound. Elsewhere (any terminal) the messages are ignored and the program falls back to text. The full list: `docs/app-protocol.md` in the Jaric documents.
* **Packages:** a tool is one file; a program with data is a **`.jc`** (a zip: `manifest.toml`, the program, `assets/`) made by `makej pack`; an Android app is an **`.apk`** made by `makej apk`.
* **Settings** are plain text files you can edit (`usr/etc/config.local`, `theme.toml`, `~/.cmshrc`; `~/.jshrc` is still read); `jaric setting` is a screen over them.
* **Standard:** every tool answers `--version` and `--help`, prints errors as `name: message`, exits 0 / 1 / 2, and is tested before a release ([docs/STANDARD.md](docs/STANDARD.md)).

## How to write programs (a tour)

```
fcode hello.jex                  # Esc leaves, Ctrl-S saves.  void main() { cout << "hi\n"; }
jexcmp hello.jex -o hello && ./hello
makej init -pro mytool            # a project with the right structure (src/, tests/, docs/, manifest.toml ...)
cd mytool && makej test && makej run
makej init -game                  # a game with Jaric Engine (library <gamej>) and 5 lessons: makej play1 ... play5
makej apk                         # the game as an Android app;  makej pack = a .jc;  makej dist = every system in manifest.toml
makej init -ai                    # a small neural network (library <xtorch>)
```
* The language: [github.com/C2k-studio/Jcmp](https://github.com/C2k-studio/Jexcmp) (`docs/LANGUAGE.md`; every example compiles). Libraries are used with `#import <name>`; your own files with `#import "name"`.
* `jexcmp -d prog.jex` finds memory errors; `jexcmp -l lib.jex -o lib.so` makes a shared library (`export` marks the entry points); `jexcmp -target arm32` builds for 32-bit ARM.
* A game: `Game g = Game::open("title"); while g.running() { g.begin(); ...draw...; g.end(); } g.close();` (clear, rect, circle, text, art, held, hit, touch, sound). In the app it draws on a surface with the graphics chip; in a terminal with half blocks.

## Using many cores

* **Building:** `makej -j 8` builds up to 8 things at once (the default is the number of cores); a target starts as soon as what it needs is done. `makej -j 1` is one by one.
* **Running:** `#multithread` on the line before a `for i in a..b` loop splits the range over all cores (no `break` / `return` inside); threads and atomics are in the language (`Atomic::`, `Thread`).
* **The compiler itself** works on one core today (it compiles itself in about 2.4 s). Its `-cache DIR` keeps the code of functions that did not change, so a second build is much faster. A parallel code generator is on the plan.
* **Speed of the code:** `jexcmp` makes native code; loops get their test at the bottom, values stay in registers, SIMD vectors (`vec`, `Simd`) use the NEON units.

## For the maker of a tool

**Layout:** `tools/` holds only the tools; `extensions/` the extensions of fcode (`fcode -ex NAME`); `install.sh` and `install-NAME.sh` and the list `tools.txt` stay at the root (they have public addresses). A tool lives in `tools/NAME/` (its source, `README.md`, `CHANGELOG.md`, `VERSION`, `LATEST`, `test.sh`, `release.sh`). A release has the tag `NAME-vX.Y.Z` with the file `NAME` and `SHA256SUMS`.
**Writing a tool, an app or a library for the project: [docs/WORK-STANDARD.md](docs/WORK-STANDARD.md) (Thai: [docs/th/WORK-STANDARD.md](docs/th/WORK-STANDARD.md)). The guide with every command and examples: [docs/GUIDE.md](docs/GUIDE.md). The rules every tool follows: [docs/STANDARD.md](docs/STANDARD.md).**

The old address `github.com/C2k-studio/Jget` leads here.

## Licences
The repository (ex, makej and the scripts) is under the licence in `LICENSE`. **jsh, jbox, fd, rg, exai, cal, wget, jpty, fcode, zipj, tarj, imgj, authj, cam, cnflink, qrcode, jrawser and mujic** are under the Mozilla Public License 2.0: each of their folders has the text.
