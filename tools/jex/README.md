# Changelog

## Unreleased
* **New words, as the owner listed them (2026-12-20):** `jex search WORD`, `jex info NAME`, `jex new NAME`, `jex publish [DIR]` (checks a library folder and says how to send it; nothing is uploaded). **Changed: `jex update`** now fetches the newer versions of the installed libraries (it was the compiler: that is `cnf update jexcmp`, and `jex update` says so); `jex lib ...` still works. The descriptions of `search` and `info` come from `docs/README.md` of Jcmp-libs (next to the index).

## 0.2.9
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.2.8 (2026-12-15)
* **Added: `jex --words`** (design 46: the commands, their operands and the flags, one on a line: `cmd`, `arg`, `flag`), so that the shell and the guess know the words of the tool.

## 0.2.7 (2026-12-14)
* **Changed:** hands the work of the compiler and the libraries to `cnf` (the command `ex` is gone).

## 0.2.6 (2026-12-13)
* **Added: help like `gh`**: `jex help COMMAND` and `jex COMMAND --help` give the page of every command; a wrong command is marked with `^`, the word that was meant is named and the commands are listed (exit 2).

## 0.2.5
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.2.4
* **Changed:** the addresses of the repository are `C2k-studio` now (the organisation was renamed); the old ones still lead to the same place.

## 0.2.3
* **Changed:** messages say `ex` where they said `jget`.

## 0.2.2
* **Fixed:** a tar with long names (PAX) was unpacked under cut names.

## 0.2.1
* **Changed:** `jex doctor` names `jex install NAME`.

## 0.2.0
* **Added:** short commands: `jex install NAME ...`, `jex list`, `jex installed`, `jex remove NAME` (the `jex lib ...` words still work).
* **Changed:** the compiler is `jexcmp` everywhere: `jex update` calls `ex update jexcmp` (or install), `jex doctor` looks for jexcmp.

## 0.1.3
* **Fixed:** `jex lib install` and `jex lib remove` took only the first name (`jex lib install png sprite tilemap` installed png only).

## 0.1.2
* **Added:** none.
* **Fixed:** unpacking an archive no longer writes through a link that is already there.

## 0.1.1
* **Added:** none.
* **Fixed:** `jex update` took the word `install` for the name of a tool.

## 0.1.0
* **Added:** `jex`, the command of the language (decision 119): `jex lib list | installed | install NAME | remove NAME | update` (the libraries of the language), `jex update` (the compiler jcmp and its Library), `jex doctor`, `--version`; the help is in the standard look (lines of at most 38 characters).

License: MPL-2.0.

## Install
```
cnf install jex
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s jex     # with curl
```

## A short lesson
1. `jex --help` shows every word of the tool.
2. `jex --version` prints the version.
3. `jex --words` lists the words for completion.
