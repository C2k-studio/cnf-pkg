# qrcode changelog

## Unreleased
* **Added: `qrcode completion bash|zsh`**: the script that completes the commands and flags of `qrcode` from `qrcode --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 6 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.3
* **Changed: the lines of `qrcode --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.2
* **Fixed: an unknown long option made a code of its own text and exited 0** (found by measuring the tools against `docs/CLI-STANDARD.md`: `qrcode --no-such-option-xyz` printed a code, exit 0): a word that starts with `--` (and is not `--version`, `--help` or `--`) now stops with `qrcode: unknown option "..."`, `see: qrcode --help` and exit code 2; after `--` every word is text, so a text that starts with `--` is made with `qrcode -- --text`. Test in `test.sh` (the exit code, the message, and the text after `--`).

## 0.1.1
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.1.0 (2026-12-06)
* **Added:** the first version: a QR code from a text (terminal or PNG), strengths L M Q H, the text from the standard input, and reading the code of a PNG picture. The library `qr` is 0.2.0 (`Qr::make`, `Qr::dark`, `Qr::mask`).
