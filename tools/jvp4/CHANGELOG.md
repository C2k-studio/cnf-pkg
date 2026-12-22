# jvp4 changelog

## 0.3.7
* **Fixed: the first line of `jvp4 --words` had no version** (it said `# jvp4`; the form of the other tools, docs/CLI-STANDARD.md section 11 and the test of each, is `# jvp4 VERSION`): now `# jvp4 0.3.7`. Test in `test.sh`.

## 0.3.6
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.3.5
* **Fixed: a program that waits for the app ends when the session dies** (the terminal is closed) instead of hanging (library exapi 0.1.5: a request to the app watches the terminal). `tools/_gh/check_ctrlc.py` checks Ctrl-C and a dead session on 16 commands: all end within 3 s and leave no process behind.

## 0.3.4
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.3.3
* **Changed: the tool uses the library `exapi` (`#import <exapi>`) instead of its own copy of exapi.j** (the copy clashed with the library once a library such as busy imports it).

## 0.3.2 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.3.1 (2026-12-06)
* **Fixed:** STOP in the window of a song only stops it (the song goes to 0:00, the button shows PLAY and plays it again); the window stays until the cross (or q / Esc). A window no longer closes when another app takes the sound (needs exshell of 2026-12-06 or newer).

## 0.3.0
* **Added:** `jvp4 play SONG` (mp3, wav, m4a, aac, ogg, opus, flac) in exshell opens a **window of the song**: its name, the time, a bar that shows where it is (touch or drag it to go there) and the buttons -10 s, pause / play, stop, +10 s; the keys: space, Left / Right (10 seconds), q. The app plays the song; when it ends the window closes. `--no-window` plays it without the window (as before). Outside exshell a .wav is still played through AAudio.
* **Changed:** the old `str(x)` is `stg(x)`; system calls by name; the keyboard raw mode is the library's.

## 0.2.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.2.0
* **Added:** `jvp4 play FILE` in exshell: a film or a song in a floating window (with the player of Android until our own decoders are made); `jvp4 pause | resume | stop`.

## 0.1.0
* `jvp4 info FILE`: the container (mp4 / mov; mkv and avi are named), the length, every track: codec, size, frames, sound format. The reader of the boxes is made of J2K only.
