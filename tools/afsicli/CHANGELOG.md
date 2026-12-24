# afsicli changelog

## 0.3.1
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.3.0
* **Changed: the song plays where you are, no new screen** (owner, 2026-12-24: "it goes to a new screen, it is not like a real CLI / TUI"): the new mode `inline` is the default. `mujic play FILE -b` plays in the background; `play_inline` shows the title and one line `▶ 1:23 ━━━━○──── 3:45   space pause  q stop`, redrawn in place (`\r` and `ESC[K`); space sends `mujic pause` / `mujic resume`, `q`, Esc or Ctrl-C sends `mujic stop`; the time is counted by afsicli (the length is from the tags); when the song ends the line stays and the prompt follows. Without a keyboard (a script) it prints "playing (m:ss)" and returns. The terminal is put back (`Term::raw_off`).
* **Changed: the modes are `inline`, `popup`, `terminal`** (`afsicli mode inline|popup|terminal`; the key `m` of the menu goes round them). `terminal` is the full-screen player of `mujic` as before; a mode file with the old word keeps working; a library without a mode file now plays inline.
* **Tests:** `test_inline.py` (pty with a pretend mujic, 6 checks: no `ESC[?1049h`, the title and the time line, the pause mark, `pause` / `resume` / `stop` reach mujic, a script only plays); `test_scan.py` follows the modes (inline -> popup in the menu, `m` from terminal goes back to inline).

## 0.2.1
- scan_dir: a file name with a tab or a new line is left out and counted (it broke the tab-separated library: the path field). test_scan.py: a file named bad<tab>name.mp3.

## 0.2.0
- Clips (mp4 mov m4v mkv webm avi) are scanned, listed and played with `afengine play FILE` (afsicli.jex: is_video, play); songs keep going through mujic (afengine inside). test_scan.py: a clip row and a pretend afengine.

## 0.1.0
- New tool: `scan` (afsicli.jex: scan_dir, read_flac, read_id3, read_wav; writes library.tsv with path, title, artist, album, seconds, format, size), `list`, `play`, `mode`, and a line menu (menu: number, /search, m, n, p, q) that plays through `mujic` (play: terminal, or popup = `-b` + OSC 7777 window).
- test_scan.py: fixtures built from the FLAC/ID3/RIFF specs; 14 checks.
