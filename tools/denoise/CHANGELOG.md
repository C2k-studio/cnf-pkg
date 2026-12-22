# Changelog

## 0.1.3
* **Changed: the lines of `denoise --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## Unreleased
* `<wav>` comes from Jcmp-libs (the copy shared with mixsf is gone).

## 0.1.2
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.1.1 (2026-12-13)
* **Added: a wrong option** is marked with `^`, the word that was meant is named, the options are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.1.0
* **Added:** the first version: `--wind` (a high-pass filter of the fourth order), `--hum 50|60` (notches), `--reduce` (spectral subtraction of steady noise, learned from the quietest tenth of the sound or from `--profile`), mono and stereo WAV.
