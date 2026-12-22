# Changelog

## 0.1.3
* **Changed: the lines of `mixsf --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## Unreleased
* `<wav>` comes from Jcmp-libs (the copy shared with denoise is gone).

## 0.1.2
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.1.1 (2026-12-13)
* **Added: a wrong option** is marked with `^`, the word that was meant is named, the options are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.1.0
* **Added:** the first version: mix WAV files with volumes (`-v`), starts (`-s`), ducking of the music under a voice (`--duck`), fades, `--norm`, a safe level (never cut), files of other rates and channels fitted, `--info`.
