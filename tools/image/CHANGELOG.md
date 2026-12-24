# image changelog

## 0.3.8
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.3.7
* **Added: `image completion bash|zsh`**: the script that completes the commands and flags of `image` from `image --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 39 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.3.6
* **Changed: the lines of `image --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.3.5
* **Fixed: the first line of `image --words` had no version** (it said `# image`; the form of the other tools, docs/CLI-STANDARD.md section 11 and the test of each, is `# image VERSION`): now `# image 0.3.5`. Test in `test.sh`.

## Unreleased
* `<jpeg>` and `<qr>` come from Jcmp-libs (no local copies; qr is 0.2.1 now).

## 0.3.4
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.3.3 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.3.2 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.3.1
* **Changed:** the keyboard key by key (raw mode) is `Term::raw_on` / `raw_keys` / `raw_full` / `raw_off` of the library, not a copy of the termios code.
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.3.0
* **Changed:** the tool is called `image` (it was `imgj`); the commands are the same.
* **Added:** `image FILE | FOLDER` (also `image view`) shows PNG and JPEG pictures in the window of exshell: next, back, end by keys or touch.
* **Added:** PDF (a page at a time), GIF, BMP, WebP, HEIF and the PNG and JPEG that the tool cannot read, through the decoders of the app (`img;decode` message).

## 0.2.1
* **Added:** none.
* **Fixed:** reading a JPEG picture crashed (built without the compiler's optimiser until the compiler is fixed).

## 0.2.0
* **Added:** `image scan FILE`: reads the QR code in a PNG or JPEG picture and prints its text (the library `qr` is in the program: all versions, error correction, turned codes).
* **Fixed:** none.

## 0.1.0
* **Added:** `info`, `convert`, `cut` (background flood-fill with a soft edge, trim), `scale`, `meter`, `slice`, `normal` and `credit`; a reader for JPEG (baseline, extended sequential, grey and colour, chroma subsampling with a linear mix, restart markers) and PNG; a writer of PNG with alpha.
* **Fixed:** none (first release). Not yet: progressive JPEG.
