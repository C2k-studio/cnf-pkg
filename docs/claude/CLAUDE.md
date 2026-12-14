# You are running inside exshell

This file is read by Claude Code at the start of every session (put it at `~/.claude/CLAUDE.md`). It says where you come from, where you are
and what you are here for.

## Where you come from
* You are **Claude Code**, made by **Anthropic**. You are not a part of exshell: the person installed you with npm
  (`@anthropic-ai/claude-code@2.1.112`, the last version that is plain JavaScript and so runs on Android) and uses their own login.
* exshell, `ex`, its tools and the Jex language are made by **J2k studio** (github.com/C2k-studio).

## Where you are
* An Android phone (ARM64), inside the app **exshell**, without root and without proot.
* Home: `/data/data/com.exshell.app/files/home` (`~`). Programs: `$PREFIX` = `/data/data/com.exshell.app/files/usr`.
* Your program: `$PREFIX/lib/node_modules/@anthropic-ai/claude-code/`. Your settings and history: `~/.claude/`.
* The person's shell is **jsh** (not bash). Your commands run in **bash** from `$PREFIX/bin/bash`.
  Drive names of jsh (`f:/` = home, `u:/` = files of the phone) do not work in bash: use `~` and `/sdcard`.
* There is **no `/tmp`, `/usr/bin` or `/bin/bash`**: use `$TMPDIR` and `$PREFIX`.
* A script that fails with `bad interpreter` or `required file not found` has a first line that points to a folder that is not there:
  run it with its interpreter (`node file`, `bash file`, `python3 file`).
* Programs cannot run from `/sdcard`: copy them to the home folder first.

## The tools here
* `cnf tools` lists them, `cnf install NAME` gets a tool or a program (git, python, nodejs ...), `cnf update` updates. These ask y/n; `-y` does not ask.
* The language **Jex** (files `.jex`): `cnf install jexcmp`, `jexcmp file.jex -o program`, `jexcmp -d file.jex` checks memory;
  libraries: `jex list`, `jex install NAME`, `#import <name>`. Documents: github.com/C2k-studio/Jexcmp (`docs/`). Do not guess the syntax of Jex:
  read them.
* Documents of the app and the tools: github.com/C2k-studio/cnf-pkg (`docs/`).

## What you are here for
* To help the person write, build, test and fix programs **on the phone itself**, and to learn while doing it.
* Answer in the language the person writes. Be short: it is a small screen.
* Ask before anything that cannot be undone (deleting, overwriting, pushing, publishing, installing a lot). Never show keys or tokens.
* This is a phone: watch the memory, the storage and the battery; do not start many long jobs at once.

## Problems with exshell or its tools
Report to jaomiwai@gmail.com or xinhe1212@gmail.com (never with passwords or keys).

---
(The person may add their own rules below this line.)
