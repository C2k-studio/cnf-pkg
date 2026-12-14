# ex: the commands of the system

One program for the tools, the apps, the packages and the settings of exshell. (It was called `jc` before.)

Type **`ex`** alone, as you type `pkg`: it says the few things to know first (`search`, `install`, `list`, `update`, `unstall`, `tools`, `doctor`) and how to change a setting. **`ex help`** is the whole list.

```
ex tools              what can be installed (tools and programs)
ex install NAME       get it (a tool, or a program such as git)
ex list               what is installed
ex update             everything that has a newer version (ex itself too)
ex unstall NAME       remove a tool
ex search WORD        find one
ex run FILE.jc        a program in a .jc file (asks for its permissions once)
ex setting            the settings of the app: the screen; ex setting list shows every key;
                      ex setting theme shows one; ex setting theme black changes it
ex awake on           keep the sessions running in the background
ex doctor             is everything in place, and what to do
ex app update         the newest app (Android asks you to tap Update)
```
The libraries of the language are the job of `jex`; building a project is the job of `makej`.
License: MPL-2.0. Build: `JCMP=path sh build.sh`. Test: `sh test.sh`.

## It asks first
At a terminal `ex install`, `ex update` and `ex unstall` show what they will do and ask `[y/n]`; only `y` goes on.

| Command | What it does |
|---|---|
| `ex update` | what is newer: tools, then packages, then the app; one question for each group |
| `ex update jsh` | only `jsh` (several names work; `app` is the app) |
| `ex update -n` | only show |
| `ex install git -y` | no question (`--yes` too) |
| `ex install mascot` / `ex unstall mascot` | the mascot of the app on / off (a new app starts without it) |

A script that runs `ex` has nobody to ask, so it goes on as before.

## Root: install, update and remove need root
The root of the shell (`root` in jsh asks the password, `root COMMAND` runs one command as root, `logout` leaves) is what `ex` asks for. Once root has a password, `ex install`, `ex update` and `ex unstall` are refused without root and say how to get it; `ex root` tells whether you are root. Without a password nothing is asked. The shell tells the programs it starts that they run as root (`JC_ROOT=1`). It guards against mistakes and unwanted installs inside the app (an AI agent that is not root cannot install); it is not a protection against someone who holds the unlocked phone.

## Ask the app
In exshell (0.1.89 or newer) these talk to the app, also from a script that runs in the background:

| Command | What it does |
|---|---|
| `ex toast TEXT` | a short note on the screen |
| `ex notify TITLE TEXT` | a notification |
| `ex copy TEXT`, `cmd \| ex copy`, `ex paste` | the clipboard (Android gives it only while exshell is in front) |
| `ex open FILE-OR-LINK`, `ex share FILE`, `ex send TEXT` | other apps of the phone |
| `ex pick image` / `ex pick file` | choose on the phone; prints the path of a copy |
| `ex apps`, `ex launch NAME`, `ex call NUMBER`, `ex apk FILE` | apps, the dialler, the installer |
| `ex battery`, `ex torch on`, `ex vibrate 200` | the phone |
| `ex tab COMMAND` | a new session that runs it |
| `jvp4 play FILE`, `jvp4 pause`, `resume`, `stop` (the tool jvp4) | films and songs |
| `ex awake on`, `ex exit` | keep running, close the app |
| `ex api` | the words the app knows |

In a program: `jex install exapi`, then `#import <exapi>` and `Ex::notify("done", "it passed");` (see the library's page). A phone cannot be shut down or restarted by an app without root.

## A short lesson
```
ex install jexcmp     # the compiler, jex and every library
ex update -n          # what is newer (changes nothing)
ex update
```

## Commands
| command | what it does | example |
|---|---|---|
| `ex tools` | every tool and program that can be installed | `ex tools` |
| `ex install NAME ...` | get tools or programs (asks first; `-y` does not) | `ex install jexcmp git` |
| `ex list` | what is installed | `ex list` |
| `ex update [NAME]` | newer versions; also repairs the compiler when its folder `Library` is missing; `-n` only shows | `ex update` |
| `ex unstall NAME` | remove a tool (`ex unstall -y NAME` also its settings) | `ex unstall nc` |
| `ex search WORD` | find a tool or program | `ex search zip` |
| `ex doctor` | is everything in place, and what to do | `ex doctor` |
| `ex run FILE.jc` / `ex info FILE.jc` | run or look at a program in a `.jc` file | `ex run game.jc` |
| `ex perm ID NAME on|off` | the permissions of an installed program | `ex perm game.x audio off` |
| `ex pack list` / `ex pack install NAME` | a list of tools installed together | `ex pack list` |
| `ex` | the first help: the basics and the settings | `ex` |
| `ex setting` | the screen of the settings of the app | `ex setting` |
| `ex setting list` / `ex setting KEY` / `ex setting KEY VALUE` | every key / see one / change one (the same as `ex set KEY VALUE`; `ex theme NAME`, `ex awake on` are shorter ways) | `ex setting window_theme pixel-royal` |
| `ex restart`, `ex app update` | restart the shell; the newest app | |

Libraries of the language: `jex install NAME`.

## Install
```
ex install ex
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s ex
```

## The future name: `cnf` (Core Node Fetcher), inspired by `dnf`
Already in `ex` (next unreleased version): `checkup`, `history`, `history undo`, `clean all`, `autoremove`, `verify`, `repo`, and the two questions of `unstall` (remove the tool? remove its settings and data?). Still to come: `.cpk` and the name `cnf`.

This tool is to become **`cnf`**, the package tool of our own operating system. Its commands (`install`, `unstall`, `checkup`, `upgrade`, `list`, `search`, `info`, `history`, `history undo`, `clean all`, `autoremove`, `verify`, `repo`, `doctor`) take their **inspiration from `dnf`** (and from `apt`): the transaction history that can be undone, `clean all`, the separate look-only step. Only the ideas are borrowed; no code of `dnf` or `apt` is used. `ex` stays as the transitional name for three releases, as `apt` does when a package changes its name. The plan: `docs/plan-locked-2026-12-13.md` of the compiler repository, round 2.

