# afsicli

The music of afsic in the terminal.

```
afsicli scan [DIR ...]     read the tags of the songs under DIR into the library (~/.afsic/library.tsv)
afsicli list [WORDS]       the library, searched on title, artist and album
afsicli [WORDS]            a menu: a number plays a song, / searches, m picks inline, popup or terminal, n p pages, q quits
afsicli play WORDS         play the first match
afsicli mode inline|popup|terminal   how songs are played (inline: where you are, no new screen)
```

Tags: FLAC (Vorbis comments, length from STREAMINFO), MP3 (ID3v2.3 and v2.4: Latin-1, UTF-16, UTF-8), WAV (length). Other formats (m4a, ogg, opus, aac) are listed by file name. Songs play through `mujic` (which uses our engine `afengine` for FLAC and WAV); clips (mp4 mov m4v mkv webm avi) play through `afengine play`. Playing goes through `mujic`: on the terminal, or in the popup window of the app (`-b` plus the window). `AFSIC_HOME` moves the library folder.

**Inline (the default):** a song plays in the background (`mujic play FILE -b`) and one line stays in the place where you are: `▶ 1:23 ━━━━○──── 3:45   space pause  q stop`; there is no new screen, the lines above stay and afterwards the terminal is as it was. `terminal` is the full-screen player of `mujic`, `popup` the window of the app.

Exit: 0 ok, 1 nothing found, 2 wrong words. Test: `sh test.sh`.

License: MPL-2.0.

## Install
```
cnf install afsicli
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s afsicli     # with curl
```

## A short lesson
1. `afsicli scan ~/Music` reads the tags into the library.
2. `afsicli list jazz` searches title, artist and album.
3. `afsicli` opens the menu: a number plays, m picks inline, popup or terminal.
