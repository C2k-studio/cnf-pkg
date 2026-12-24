# cam changelog

## 0.4.8
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.4.7
* **Added: `cam completion bash|zsh`**: the script that completes the commands and flags of `cam` from `cam --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 3 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.4.6
* **Changed: the lines of `cam --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.4.5
* **Fixed: the first line of `cam --words` had no version** (it said `# cam`; the form of the other tools, docs/CLI-STANDARD.md section 11 and the test of each, is `# cam VERSION`): now `# cam 0.4.5`. Test in `test.sh`.

## Unreleased
* `<jpeg>` and `<qr>` come from Jcmp-libs (no local copies; qr is 0.2.1 now).

## 0.4.4
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.4.3 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.4.2
* **Added:** the viewer of photos in the app (long press on a photo): `camera-exai` — "faces" / "look" ask exai about the photo and the answer shows as a message.

## 0.4.1
* **Changed:** the keyboard key by key (raw mode) is `Term::raw_on` / `raw_keys` / `raw_full` / `raw_off` of the library, not a copy of the termios code.
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.4.0 (needs the app after 0.1.137; not released yet)
* **Added:** the camera has three modes, **VIDEO · PHOTO · SCAN** (swipe across or touch the name); a **film** is started and ended with the red round button (a clock shows the time, the file is `VID_DATE_TIME.mp4` next to the photos, no sound yet); `cam video` prints the path of the film; zoom buttons **1x 2x 4x**; a **burst**: hold the round button (a counter, a picture every quarter of a second, `IMG_TIME_N.jpg`); **a QR code is read in every mode** (a card shows what to do), not only in SCAN, and not while a film is made.
* **Changed:** `cam` opens with all the modes and pictures of 12 million dots; the pictures that only look for a code are made smaller by the app and do not become the little "last picture".
* **Fixed:** none.

## 0.3.2
* **Added:** `-popup` puts the camera into a floating window of exshell, `--full` on the whole screen.

## 0.3.1
* **Added:** none.
* **Fixed:** photos go to `u:/Pictures`; the camera was turned the wrong way.

## 0.3.0 (app 0.0.151)
* **Added:** `cam history [-n N]` (the codes that were read, kept in `~/.cache/jaric/cam-history.txt`); in the camera of the app: **tap to focus** (a ring), **double tap** zoom 1x / 2x and a label of the zoom, a **timer** (3 or 10 seconds with a number), a **grid**, the **volume keys are the shutter**, the preview follows when the phone is turned, the picture of the gallery is copied off the screen thread.
* **Fixed:** none.

## 0.2.1
* **Changed:** photos are kept in `u:/DCIM/Jaric/` (the gallery of the phone shows them; it was the folder for temporary files); `CAM_DIR` chooses another folder.
* **Fixed:** none.

## 0.2.0
* **Added:** `cam` alone: the camera with the tabs PHOTO and SCAN (app 0.0.147): pinch to zoom, a light, the turn of the camera, a frame for the code; a code that is read shows a **card** with what it is: a link opens with one touch, a Wi-Fi code copies its password, a two-step login code goes to `authj`, any text can be copied or used (printed). `cam photo` and `cam scan` stay for scripts.
* **Fixed:** none.

## 0.1.0
* **Added:** `cam photo` (the round button or `--after`, `--front`) and `cam scan` (reads QR codes with the camera; `--timeout`, `--keep`) for the terminal of the Jaric app 0.0.146; the messages `ESC ] 7777 ; camera ; open / shot / flip / close`.
* **Fixed:** none (first release).
