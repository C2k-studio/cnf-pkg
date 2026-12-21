# cnf: the commands of the system (was `ex`)

**`ex` is now `cnf`** (Core Node Fetcher, the package tool of Chemora OS; inspired by `dnf`). The old name `ex` is gone (2026-12-14): there is no program called `ex` any more; `cnf` takes away an old `ex` file that it finds beside itself. The history of the old releases is in CHANGELOG.md under the name ex.

One program for the tools, the apps, the packages and the settings of cmf. (It was called `jc` before.)

Type **`cnf`** alone, as you type `pkg`: it says the few things to know first (`search`, `install`, `list`, `update`, `unstall`, `tools`, `doctor`) and how to change a setting. **`cnf help`** is the whole list.

```
cnf tools              what can be installed (tools and programs)
cnf install NAME       get it (a tool, or a program such as git)
cnf install --all      every tool that is not here yet (a flag: `all` alone is not a name)
cnf prepare            bring the system libraries (`pack/base.txt`: openssl, zlib, libcurl ...) and keep them new, like the base of dnf; the app does it at the first start and once a day
cnf scanup             look at every tool: installed or not, the newest or older (the animation scanup: a radar sweeps, the log under it)
cnf update             looks first (the same animation: the radar keeps spinning while it asks), lists the older tools, asks `[y/n]`, then installs (cnf itself too)
cnf list               what is installed
cnf unstall NAME       remove a tool
cnf search [WORD]      find one: the radar scans the whole list (every tool is a dot), then says what it found, with NEW / BUG / OLD under the tool
cnf run FILE.cpk        a program in a .cpk file (asks for its permissions once)
cnf setting            the settings of the app: the screen; cnf setting list shows every key;
                      cnf setting theme shows one; cnf setting theme black changes it
cnf awake on           keep the sessions running in the background
cnf doctor             is everything in place, and what to do
cnf app update         the newest app (Android asks you to tap Update)
```
The libraries of the language are the job of `jex`; building a project is the job of `makej`.
License: MPL-2.0. Build: `JCMP=path sh build.sh`. Test: `sh test.sh`.

## It asks first
At a terminal `cnf install`, `cnf update` and `cnf unstall` show what they will do and ask `[y/n]`; only `y` goes on.

| Command | What it does |
|---|---|
| `cnf update` | what is newer: tools, then packages, then the app; one question for each group |
| `cnf update jsh` | only `jsh` (several names work; `app` is the app) |
| `cnf update -n` | only show |
| `cnf install git -y` | no question (`--yes` too) |
| `cnf install mascot` / `cnf unstall mascot` | the mascot of the app on / off (a new app starts without it) |

A script that runs `ex` has nobody to ask, so it goes on as before.

## Root: install, update and remove need root
The root of the shell (`root` in jsh asks the password, `root COMMAND` runs one command as root, `logout` leaves) is what `ex` asks for. Once root has a password, `cnf install`, `cnf update` and `cnf unstall` are refused without root and say how to get it; `ex root` tells whether you are root. Without a password nothing is asked. The shell tells the programs it starts that they run as root (`JC_ROOT=1`). It guards against mistakes and unwanted installs inside the app (an AI agent that is not root cannot install); it is not a protection against someone who holds the unlocked phone.

## Ask the app
In cmf (0.1.89 or newer) these talk to the app, also from a script that runs in the background:

| Command | What it does |
|---|---|
| `cnf toast TEXT` | a short note on the screen |
| `cnf notify TITLE TEXT` | a notification |
| `cnf copy TEXT`, `cmd \| cnf copy`, `cnf paste` | the clipboard (Android gives it only while cmf is in front) |
| `cnf open FILE-OR-LINK`, `cnf share FILE`, `cnf send TEXT` | other apps of the phone |
| `cnf pick image` / `cnf pick file` | choose on the phone; prints the path of a copy |
| `ex apps`, `cnf launch NAME`, `cnf call NUMBER`, `ex apk FILE` | apps, the dialler, the installer |
| `cnf battery`, `cnf torch on`, `cnf vibrate 200` | the phone |
| `cnf tab COMMAND` | a new session that runs it |
| `jvp4 play FILE`, `jvp4 pause`, `resume`, `stop` (the tool jvp4) | films and songs |
| `cnf awake on`, `cnf exit` | keep running, close the app |
| `cnf api` | the words the app knows |

In a program: `jex install exapi`, then `#import <exapi>` and `Ex::notify("done", "it passed");` (see the library's page). A phone cannot be shut down or restarted by an app without root.

## A short lesson
```
cnf install jexcmp     # the compiler, jex and every library
cnf update -n          # what is newer (changes nothing)
cnf update
```

## Commands
| command | what it does | example |
|---|---|---|
| `cnf tools` | every tool and program that can be installed | `cnf tools` |
| `cnf install NAME ...` | get tools or programs (asks first; `-y` does not) | `cnf install jexcmp git` |
| `cnf install NAME --repo OWNER/REPO` | take the newest release of that repository of GitHub (SHA256SUMS of the release is checked; nothing else is tried when it fails) | `cnf install simucli --repo C2k-studio/simu-cpu` |
| `cnf list` | what is installed | `cnf list` |
| `cnf update [NAME]` | newer versions; also repairs the compiler when its folder `Library` is missing; `-n` only shows | `cnf update` |
| `cnf unstall NAME` | remove a tool (`cnf unstall -y NAME` also its settings) | `cnf unstall nc` |
| `cnf search WORD` | find a tool or program | `cnf search zip` |
| `cnf doctor` | is everything in place, and what to do | `cnf doctor` |
| `cnf run FILE.cpk` / `cnf info FILE.cpk` | run or look at a program in a `.jc` file | `cnf run game.jc` |
| `cnf perm ID NAME on|off` | the permissions of an installed program | `cnf perm game.x audio off` |
| `cnf pack list` / `cnf pack install NAME` | a list of tools installed together | `cnf pack list` |
| `ex` | the first help: the basics and the settings | `ex` |
| `cnf setting` | the screen of the settings of the app | `cnf setting` |
| `cnf setting list` / `cnf setting KEY` / `cnf setting KEY VALUE` | every key / see one / change one (the same as `cnf set KEY VALUE`; `cnf theme NAME`, `cnf awake on` are shorter ways) | `cnf setting window_theme pixel-royal` |
| `cnf restart`, `cnf app update` | restart the shell; the newest app | |

Libraries of the language: `jex install NAME`.

**Where a tool comes from.** The file `sources.txt` of cnf-pkg names the repository of the owner of a tool (`simucli C2k-studio/simu-cpu`). `cnf update` and `cnf install` read the newest release in the feed of that repository (`releases.atom`: no API, no token), download the program from that release and check it against the `SHA256SUMS` of that release; a tool without a line, or a repository that cannot be read, comes from the releases of cnf-pkg as before. A repository can say its own tag in a file `cnf-package.txt` at its root (`NAME TAG`, the tag holds `{V}` for the version). `cnf history` shows `[taken from the repository OWNER/REPO]` for such a step.

## Install
```
cnf install ex
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s ex
```

## The future name: `cnf` (Core Node Fetcher), inspired by `dnf`
Already in `ex` (next unreleased version): `checkup`, `history`, `history undo`, `clean all`, `autoremove`, `verify`, `repo`, and the two questions of `unstall` (remove the tool? remove its settings and data?). Still to come: `.cpk` and the name `cnf`.

This tool is to become **`cnf`**, the package tool of our own operating system. Its commands (`install`, `unstall`, `checkup`, `upgrade`, `list`, `search`, `info`, `history`, `history undo`, `clean all`, `autoremove`, `verify`, `repo`, `doctor`) take their **inspiration from `dnf`** (and from `apt`): the transaction history that can be undone, `clean all`, the separate look-only step. Only the ideas are borrowed; no code of `dnf` or `apt` is used. The old name `ex` is gone. The plan: `docs/plan-locked-2026-12-13.md` of the compiler repository, round 2.


## The guess of a wrong word
`cnf instal` says `did you mean: cnf install`. The guess counts two letters swapped as one change, a key next to the right one as half a change, puts a name that starts with the typed word first (`inst`), and allows more changes for a longer word; it names the best first and leaves out a much worse one. A test of 25 typos is in `test.sh`. The plan to let every tool export its words for the guess (`TOOL --words`) and the shape core / command / sub / flag like `gh`: `docs/design/46-command-words.md` of the compiler repository.


## The animations and the colours (owner, 2026-12-15)
The libraries `anim`, `animsfx`, `busy` and `cgate` draw them; they show on a terminal only (not in a pipe, off with `NO_COLOR`).
* **radar** (scans: `cnf search`, `cnf scanup`, the look of `cnf update`): a dot for every tool: **green = new, red = stuck, obsolete or with a bug, white = normal, yellow = an older version is installed**; the log is under it; at the end a key of the colours.
* **A download** has its own look: **satellite** (default: a communication satellite sends packets down to a ground station, the tank fills), **wave**, **stream** or **radar**: `CNF_LOOK=wave cnf install clang` (`none` = only the bars). One or two files show the block File / bar / Downloaded / Speed; the install of many packages is parallel (4 at a time).
* **Sounds** (in the app cmf): `radar_sweep` when a scan starts, `target_acquired` at the first thing found, `radar_ping` at the end; on a plain terminal the end rings the bell. `cmf set bell off` for none.
* **The state of the tools** is `pack/status.txt` of cnf-pkg: `NAME|new|EXPIRY_EPOCH|text`, `NAME|bug|text`, `NAME|dead|text` (a tool whose description begins with `Old name`, `Moved to` or `(` is obsolete by itself).
* `cnf prepare`: the system libraries (`pack/base.txt`) are brought and kept new; the app does it at the first start and once a day.
