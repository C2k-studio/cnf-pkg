# How it all works

For: anyone who wants the short picture. Assumes nothing.

```
 you type -> jsh (the shell) -> a program (fcode, makej, mujic, your own ...)
                 |                      |  text goes to the terminal
                 |                      |  pictures, sound, video, settings: messages  ESC ] 7777 ; ... BEL
              jpty (a pseudo terminal)  v
                 +------------- the Jaric app (Android) ---- screen, speakers, touch, clipboard
```
* **Everything is a program** that reads the keyboard and writes text; the Jaric app draws that text, and also understands small messages (`7777;gfx`, `7777;audio`, `7777;video`, `7777;theme`, ...) so a program can show a picture or play a sound. Elsewhere (any terminal) the messages are ignored and the program falls back to text. The full list: `docs/app-protocol.md` in the Jaric documents.
* **Packages:** a tool is one file; a program with data is a **`.jc`** (a zip: `manifest.toml`, the program, `assets/`) made by `makej pack`; an Android app is an **`.apk`** made by `makej apk`.
* **Settings** are plain text files you can edit (`usr/etc/config.local`, `theme.toml`, `~/.cmshrc`; `~/.jshrc` is still read); `jaric setting` is a screen over them.
* **Standard:** every tool answers `--version` and `--help`, prints errors as `name: message`, exits 0 / 1 / 2, and is tested before a release ([docs/STANDARD.md](../STANDARD.md)).
