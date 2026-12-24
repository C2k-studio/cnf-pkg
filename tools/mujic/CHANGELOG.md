# mujic changelog

## Unreleased
* **Added: `mujic completion bash|zsh`**: the script that completes the commands and flags of `mujic` from `mujic --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).

## 0.15.8
- mujic.jex (player list, haveOwn, messages) and own_engine_test.py: the own engine is called `afengine` (was jvp4).

## 0.15.7
* **Added: FLAC and WAV are played by our own engine** (`snd_play`, `choose_backend`; jvp4 0.4.0 has the FLAC decoder in Jex): outside the Jaric app a FLAC or WAV file goes to `jvp4 play --no-window` when `jvp4` is installed, whatever other player is there; other formats still go to mpv, ffplay or mpg123 (jvp4 is the last in the list, for a phone that has none of them, and then an MP3 gets the message "jvp4 plays FLAC and WAV; for this format install mpv ... (our MP3 and AAC decoders are still to come)"). Test: `own_engine_test.py` (pretend jvp4 and mpv in a folder of their own).

## 0.15.6
* **Changed: the lines of `mujic --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.15.5
* **Fixed: the first line of `mujic --words` had no version** (it said `# mujic`; the form of the other tools, docs/CLI-STANDARD.md section 11 and the test of each, is `# mujic VERSION`): now `# mujic 0.15.5`. Test in `test.sh`.

## 0.15.4
* **Fixed: an unknown long option was taken for the name of a song** (`mujic --no-such-option-xyz` looked for a song of that name and exited 1): a word that starts with two dashes and is not an option now stops with `mujic: unknown option "..."`, `see: mujic help` and exit code 2 (CLI-STANDARD section 3). Test in `test.sh`.

## 0.15.3
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.15.2
* **Changed:** the keyboard key by key (raw mode) is `Term::raw_on` / `raw_keys` / `raw_full` / `raw_off` of the library, not a copy of the termios code.
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.15.1
* **Added:** it reads the shared settings of `jaric settings`.
* **Fixed:** none.

## 0.15.0
* **Added:** albums.
* **Fixed:** none.

## 0.14.0
* **Added:** the folder of songs (jsong) is the library.
* **Fixed:** none.

## 0.13.0
* **Added:** lyrics from folders of `.lrc` files, found by name.
* **Fixed:** none.

## 0.12.0
* **Added:** a start page (terminal, window, CD deck), `mujic mode`.
* **Fixed:** none.

## 0.11.0
* **Added:** colour themes.
* **Fixed:** a song was listed twice.

## 0.10.0
* **Added:** `mujic cd` (the CD deck).
* **Fixed:** none.

## 0.9.0
* **Added:** `mujic window`.
* **Fixed:** none.

## 0.8.0
* **Added:** the playlist plays in the background, next and previous.
* **Fixed:** none.

## 0.7.0
* **Added:** play in the background (`-b`, `bg`), pause, resume, stop, play a file of any folder.
* **Fixed:** `mujic play Blonde.mp3` found nothing.

## 0.6.0
* **Changed:** the songs that `/scan` finds go into the list at once and stay there (the file `.library` in the music folder keeps their paths); the list shows them by name. `mujic scan --add` does the same from the command line.
* **Added:** `/remove NAME` (and `mujic remove [-f] NAME`) takes a song out of the list; the file stays. A song of the music folder is the file itself, so it needs `-f`, which deletes the file (and its `.lrc` / `.txt`). `/mv` refuses a scanned song (it is not in the music folder).

## 0.5.0
* **Added:** `/scan [-s SECONDS] [PATH ...]` (and `mujic scan ...` for scripts): finds songs of at least SECONDS (default 60) in the home folder and the phone storage, or in the PATHs, and shows them in a list to play. The length comes from the header of `.wav` and `.mp3` (also Xing / Info of variable rate) and is a guess from the size (`~`) for other formats.
* **Changed:** the folder of the songs is hidden, `~/.music`; an old `~/music` is moved there once.

## 0.4.1
* **Added:** the buttons of the notification of the Jaric app (previous, pause, next) work: the app sends `7777;media;prev|pause|next` and mujic runs the same as `/prev`, `/pause`, `/next`.

## 0.4.0
* **Added:** mujic is a small terminal. `/dir [PATH]` (or `dir`, `ls` typed alone) opens a picker of folders and songs: Enter on a folder goes in (`..` goes up), Enter on a song plays it from where it is; `/dir FILE` and `/play PATH` play a song by its path; `/cd PATH`, `/pwd`; `~`, `:/`, `f:`, `0:`, `r:` work in paths. `!command` runs a shell command in that folder (jsh when it is installed, so drives work) and shows the lines in a third view (Tab: songs, lyrics, output).
* **Changed:** Tab now cycles songs, lyrics, output. The test `ui_test.py` covers `/dir`, entering a folder, playing by path, `!command` and `/pwd`.

## 0.3.3
* `mujic -session [arguments]`: in the Jaric app the player opens in a tab of its own and the shell stays free (elsewhere it runs here as before).

## 0.3.2
* `/import PATH` copies a song, or the songs of a folder, into the music folder.
* `/get ADDRESS` of YouTube, YouTube Music, TikTok or SoundCloud runs `yt-dlp` when it is installed (`pip install yt-dlp`; mujic does not include it). Use it only for songs you may download.

## 0.3.1
* `/mv NAME FOLDER` moves a song (and its `.lrc` / `.txt`) into a folder of the music folder; the folder is made when it is not there; `/mv NAME .` brings it back. The songs in the folders one level down are listed as `folder/song`.

## 0.3.0
* A new screen like the chat of Claude Code: a typing box at the bottom, the commands open as a menu when the line starts with `/` (/play /pause /next /prev /stop /queue /lyrics /get /find /shuffle /repeat /volume /seek /help /quit), pickers to choose from (songs, the free catalog, the results of the Internet Archive; type to narrow, arrows, Enter, Esc), plain words find a song and play it, Thai and other letters can be typed. Keys with an empty box: Enter plays, Space pauses, left / right seek, Tab songs / lyrics, Esc leaves.

## 0.2.1
* Esc leaves the player (it clears the find first).

## 0.2.0
* Shuffle (z), repeat off/all/one (r), volume (+ and -, in the Jaric app), find in the list (/), Esc clears the find; the app keeps the volume between songs.

## 0.1.0
* The player (list, synced lyrics, time bar), `list`, `catalog`, `get` (catalog name, address, archive:ID), `find` (archive.org), `lyrics` (lrclib.net). Sound: the Jaric app (message ESC ] 7777 ; audio), termux-media-player, mpv, ffplay or mpg123.
