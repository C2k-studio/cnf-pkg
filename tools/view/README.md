# view: look at a file, whatever it is

```
view photo.jpg           a picture or a PDF: opens the tool image (a window in cmf)
view notes.txt           a text: opens less (page by page, search)
view film.mp4            a video: the tool afengine (afengine play)
view song.mp3            a song: the tool mujic (mujic play)
view program             a file that is not text: the bytes, as hex and letters
view ~/Pictures          a folder: the names in it, with sizes
view a.jpg b.txt         several files, one after the other
```
`view` finds out what a file is by its name (`.png`, `.mp3` ...) and by its first bytes (a PNG, a JPEG, a GIF, a PDF; a zero byte means "not text"), then gives it to the tool that shows that kind. You do not have to remember which tool.

## Commands
| Option | What it does |
|---|---|
| `view -x FILE` | the bytes of any file (the first 1 MB): offset, 16 bytes in hex, the letters |
| `view -t FILE` | as a text, whatever it is |
| `view -k FILE` | only say what kind it is: `picture`, `pdf`, `video`, `audio`, `text`, `binary`, `folder` |

Without a terminal (the output goes to a pipe or a file) a text or the bytes are printed and nothing is opened; a picture, a video or a song says that it needs a terminal. The tools are looked up in the PATH; one that is missing is named: `cnf install image less afengine mujic`.

## Install
```
cnf install view
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s view     # with curl 
```
Both check the SHA-256 of the file before anything is installed. Update later with the same command.

## A short lesson
1. `view README.md`: a text in `less` (`q` leaves).
2. `view -k photo.jpg` says `picture`; `view photo.jpg` shows it in a window.
3. `view -x program | head -3`: the first bytes of a program.

## Build
```
sh build.sh            # JCMP=path chooses the compiler
sh test.sh             # needs python3
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
