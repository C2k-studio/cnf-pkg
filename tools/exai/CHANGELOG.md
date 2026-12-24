# exai changelog

## Unreleased
* **Added: `exai completion bash|zsh`**: the script that completes the commands and flags of `exai` from `exai --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 9 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.4.8
* `<jpeg>` comes from Jcmp-libs (no local copy).

## 0.4.8
* **Fixed: a program that waits for the app ends when the session dies** (the terminal is closed) instead of hanging (library exapi 0.1.5: a request to the app watches the terminal). `tools/_gh/check_ctrlc.py` checks Ctrl-C and a dead session on 16 commands: all end within 3 s and leave no process behind.

## 0.4.7
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.4.6
* **Changed: the tool uses the library `exapi` (`#import <exapi>`) instead of its own copy of exapi.j** (the copy clashed with the library once a library such as busy imports it).

## 0.4.5 (2026-12-15)
* **Added: a spinner while the model looks for faces** (library busy; a terminal only).

## 0.4.4 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.4.3 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.4.2
* **Changed:** the keyboard key by key (raw mode) is `Term::raw_on` / `raw_keys` / `raw_full` / `raw_off` of the library, not a copy of the termios code.
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.4.1
* **Changed:** the addresses of the repository are `C2k-studio` now (the organisation was renamed); the old ones still lead to the same place.

## 0.4.0
* **Added:** `exai look PHOTO [--json]`: the colours (red, orange, yellow, green, cyan, blue, purple, pink, brown, white, grey, black, with how much of each) and the light (dark, normal, bright, backlit; how much is blown out or black), in plain code: no model, no NPU. The step before the models for objects and QR codes (see the plan).

## 0.3.0
* **Added:** in the exshell app (0.1.101 or newer) the app talks to the NPU for exai: `info`, `faces` and `scan` ask the app.
* **Fixed:** in the app `exai` stopped while it asked for the NPU.

## 0.2.1
* **Added:** `exai scan` says at the end how many pictures it searched (their size and turn, the time of each) and why any could not be read; the camera shows a note when no picture comes; each step says what it does.
* **Fixed:** it could end without a word.

## 0.2.0
* **Added:** `exai scan`: looks for faces through the camera of the phone (exshell 0.1.99 or newer), draws the boxes on the picture of the camera; `--once`, `--keep`, `--back`, `--timeout`.
* **Fixed:** a photo that the camera saved lying (EXIF orientation) was searched lying; large pictures were slow to prepare (4 s, now under 1 s).

## 0.1.0
* **Added:** the first release: `exai faces PHOTO` finds faces in a JPG or PNG on the NPU of the phone (`-o` draws the boxes, `-s 640` for small faces), `exai info`.
* **Fixed:** none.
