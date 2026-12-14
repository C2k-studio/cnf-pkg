# The guide: every command, with examples

For the exshell app and any Linux ARM64 terminal. Install: [INSTALL.md](INSTALL.md); problems: [ERRORS.md](ERRORS.md). `NAME --help` or `help` inside `jsh` gives the short form; this is the long one. Every example is run in `jsh` unless it says otherwise.

## 1. jsh: the shell
**Typing.** Arrows move; Home / End (or Ctrl-A / Ctrl-E) go to the ends; Delete and Backspace erase one letter (a Thai vowel alone); Ctrl-U erases the line; Ctrl-C cancels; Ctrl-D on an empty line leaves. Up / Down walk through the history. The **grey text** after the cursor is a guess (the newest history line that continues yours, else a command or file name): **Tab** takes it; with no guess, Tab shows the choices and fills what they share. Ctrl-J starts another line of the same command (Enter runs all).

**Running things.**
```
echo hello world           # a built-in
ls -l                      # no ls in the PATH: jsh runs the jbox command (dir -l is the same)
a ; b                      # a, then b
a && b                     # b only if a worked
a || b                     # b only if a failed
long_job &                 # in the background;  jobs  lists, wait  waits;  Ctrl-Z stops the job in front, bg / fg go on
```
**Pipes and files.**
```
cat notes.txt | grep todo | sort | uniq   # the output of one is the input of the next
echo one > f.txt           # write (replaces)
echo two >> f.txt          # add to the end
sort < f.txt               # read from a file
prog 2> errors.txt         # the errors of prog go to a file
prog > all.txt 2>&1        # output and errors to one file      (also:  prog &> all.txt)
echo oops 1>&2             # write to the errors
cat <<EOT                  # a here-document (in a script or several lines): until the line EOT
text with $HOME
EOT
cat <<<"one line"          # a here-string
```
**Variables and quoting.**
```
NAME=jao                   # or  export NAME=jao  (programs you start see it)
echo "hi $NAME" 'no $NAME' # "..." expands $, '...' does not
echo $?                    # the status of the last command (0 = worked)
echo $(date)               # the output of a command inside a word
echo $((2 + 3 * 4))        # arithmetic: + - * / %  ( )  < > <= >= == !=
ls *.txt  ?.log            # globs
cd ~/notes ; pwd
alias ll="ls -l"           # aliases;  unalias ll
```
**Scripts** (a file `build.jsh`, run with `jsh build.jsh` or `source build.jsh`):
```
#!/usr/bin/env jsh
name=$1
if [ -f "$name" ]; then
    echo "$name is a file"
elif [ -d "$name" ]; then
    echo "$name is a folder"
else
    echo "no $name"
fi
for f in *.jex; do echo "building $f"; jexcmp $f -o ${f%.jex}; done      # (the ${..%..} cut is not there yet: use  jexcmp $f -o out )
i=0
while [ $i -lt 3 ]; do i=$((i+1)); if [ $i -eq 2 ]; then continue; fi; echo i=$i; done
greet() { echo "hello $1"; return 0; }
greet world
read ANSWER                # reads a line from the keyboard
```
`test` / `[ ]`: `-f -d -e -z -n`, `= !=`, `-eq -ne -lt -gt -le -ge`, `!`. Other built-ins: `cd pwd echo history export unset env type which source exit help install`.
Type `ex` alone for the first help (as `pkg`): the few basic words and how to change a setting; `cnf help` is the whole list. `cnf tools` lists the tools; `cnf install jexcmp fcode` fetches them. In exshell the app is set with `cnf setting` (the screen), `cnf setting list` (every key), `cnf setting KEY` (see one), `cnf setting KEY VALUE` (change one); `cnf theme NAME` and `cnf font NAME` are short ways.

### Prompt colours
In `~/.jshrc`:  `export JSH_COLOR_MARK=sky`  (and `JSH_COLOR_NAME`, `JSH_COLOR_PATH`, `JSH_COLOR_ERROR`). A value: white grey black red green blue sky cyan yellow orange magenta, `#ff8800` or `255,136,0`. The mark is white, red after a failed command.

## 2. jbox: the small commands
Run as `ls`, or `jbox ls`. A file name `-` (or none) means the input from a pipe.
| Command | Does | Examples |
|---|---|---|
| `dir` (`ls`) | list a folder; `-a` also hidden, `-l` long | `dir -a ~` |
| `tree` | the tree of a folder; `-a`, `-L N` depth | `tree -L 2 src` |
| `date` | the time now (UTC); `date +%s` the seconds since 1970 | `date` |
| `du` `stat` | the bytes under a folder (`-h` readable); size of a file | `du -h ~/src` |
| `xargs` | the words of the input become more arguments | `find . -name '*.tmp' \| xargs rm` |
| `sed` | replace in every line: `sed 's/old/new/g'` (plain text, not a pattern) | `sed 's/foo/bar/' f.txt` |
| `less` | one page at a time: space next, `b` back, Enter a line, `q` quit | `less long.txt` |
| `find` | `find [FOLDER] [-name PATTERN] [-type f\|d] [-maxdepth N]` | `find . -name '*.jex'` |
| `cat` | show files | `cat a.txt b.txt` |
| `head` `tail` | first / last lines, `-n N` | `tail -n 20 log.txt` |
| `wc` | count; `-l` lines `-w` words `-c` bytes | `cat f \| wc -l` |
| `grep` | lines with a text; `-n` numbers `-v` the others `-i` any case | `grep -n todo *.jex` |
| `sort` `uniq` | sort lines (`-r` backwards); drop repeated neighbours | `sort -r words \| uniq` |
| `cut` | one field: `cut -d : -f 2` | `cut -d , -f 3 data.csv` |
| `tr` | change letters: `tr abc xyz`; delete: `tr -d ' '` | `echo hello \| tr l L` |
| `diff` | `< only in the first`, `> only in the second`; status 1 if different | `diff old.txt new.txt` |
| `tee` | show and write (`-a` add) | `make \| tee build.log` |
| `cp` `mv` `rm` | copy, move, remove (`rm -f` no questions) | `cp a.txt b.txt` |
| `mkdir` `rmdir` `touch` | make a folder (`-p` with parents), remove an empty one, make or touch a file | `mkdir -p a/b/c` |
| `ln -s` | a symbolic link: `ln -s TARGET LINK` | `ln -s /sdcard sd` |
| `chmod` | `chmod 755 f`, `chmod +x f` | `chmod +x run.jsh` |
| `basename` `dirname` | the last part / the folder of a path | `basename /a/b.txt` |
| `seq` | numbers: `seq 5`, `seq 2 6` | `for i in $(seq 3); do echo $i; done` |
| `sleep` `clear` `env` `kill` `true` `false` | wait seconds; clear the screen; show the environment; `kill [-9] PID`; always 0 / 1 | |

More (jbox 0.6.0): `rev` (lines backwards), `paste a b`, `fold -w 40`, `printf '%s=%d\n' a 5`, `realpath x/../y`, `base64 file` / `base64 -d`, `sha256sum file`, `cmp a b`, `uname -a`, `hostname`, `whoami`, `uptime`, `free`, `nproc`, `yes text | head`.

## 3. fcode: the editor
`fcode FILE` (a new name makes a new file). Save: **Ctrl-S**. Quit: **Ctrl-Q** (twice when there are unsaved changes). Command bar: **Ctrl-E**.
All keys, settings and extensions: [fcode](../tools/fcode/README.md).

## 4. cgate: download
```
cgate https://example.com/f.tar.gz        # saved as f.tar.gz  (a progress bar shows)
cgate URL -o name.ext                      # another name   (-o - : to the screen)
cgate -sh URL arg1                         # download a script and run it
cnf tools                            # the tools of cnf-pkg
cnf install fcode jsh jbox                  # install tools (checked with SHA-256)
jex list                                 # libraries of the Jex language
jex install NAME / remove NAME
cgate --update                             # replace cgate by the latest release
```
In exshell no `curl` is needed.

## 5. makej: build projects
`makej init` writes a file `makej`; `makej init -ai` writes an AI project that uses the library `xtorch` (`jex install xtorch`; steps `train` on `data/data.csv` and `ask`). Then:
```
makej                 # build everything          makej -j 4   # 4 jobs at once
makej NAME            # one target and what it needs      makej -v   # show the commands
```
The file (TOML): `[program.NAME] main = "src/a.jex" flags = ""`, `[library.NAME] main = "x.jex" flags = "-l"`, `[step.NAME] run = "sh test.sh" needs = "NAME"`. A program is built again only when a `.jex` / `.j` file below its folder is newer.

## 6. jexcmp: the language
```
jexcmp hello.jex -o hello      # compile      ./hello
jexcmp prog.jex -d -o prog     # with checks of memory and indexes
jexcmp prog.jex -target arm32 -o prog32
jexcmp lib.jex -l -o lib.so    # a shared library (functions marked export)
jexcmp prog.jex -show main     # the code of one function
jexcmp -version
```
A first program:
```
#import <stdlib>
void main() {
    cout << "hello\n";
}
```
`cnf install jexcmp` brings the compiler and its library. The tutorial and the reference are in the repository of the language.

## 6b. zipj, unj, tarj, gzj: archives
Install: `cnf install zipj`, `cnf install tarj` (each also makes its second name: `unj`, `gzj`).
```
unj test.zip                open here, no folder          unj test.zip -f   into a folder named test
unj test.zip -o dest        into dest                     unj test.zip -l   only list
unj test.zip -p secret      a password (without -p it is asked, nothing is shown)
zipj out.zip a.txt folder   make a zip                    zipj out.zip a -P secret   with a password
tarj c out.tar.gz src       make a tar (.gz / .tgz: gzip too)
tarj x out.tar.gz -o dest   open (a gzip inside is found)  tarj t out.tar   list
gzj notes.txt               make notes.txt.gz              gzj -d notes.txt.gz   open it
```

### Bars and many cores
`makej -j 8` builds up to 8 targets at once; on a terminal it shows a bar for each: `[||||||||        ] 62%  game  registers`, and when one big program is compiled on many processes, a bar for each core under it. `makej -j 1` is one by one. The number of cores is what the system lets this program use (`nproc`); Termux in the background may get only a few, so keep it on the screen (`termux-wake-lock`) for a big build.

## 5b. makej init -pro: the structure of a project
`makej init -pro NAME` makes a folder with `src/` (`main.jex`, `lib/`), `tests/` (a runner), `docs/`, `assets/`, `scripts/release.sh`, `manifest.toml`, `VERSION`, `CHANGELOG.md`, `README.md`, `.gitignore` and a build file with `makej`, `makej run`, `makej test`, `makej release`. Your own parts go in `src/lib/*.j` (found by `#import "name"` through `flags = "-I src/lib"`).

## 6d. Jaric Engine: games with makej init -game
`jex install gamej`, then `makej init -game` in an empty folder. You get `src/main.jex` (a small game), `lessons/lesson1..5.jex`, `manifest.toml`, `README.md`.
```
makej run            build and play the game          makej play1 .. play5   the lessons (window, move, gravity, hit and score, pictures and sound)
makej targets        the systems: android (apk), jaric (.jc of Jaric OS), linux
makej dist           build for every system named in manifest.toml (os = ...); makej init -game -os android|jaric|linux|all
makej apk            make an Android app _out/NAME.apk (the runner + the game + jpty + assets/; needs aapt2 ecj d8 zipalign apksigner and android.jar; arrows and two buttons are drawn on the screen)
makej pack           make _out/game.jc, the package of the game (a zip: manifest.toml, the program, assets/)
```
The library `<gamej>`: `Game g = Game::open("title"); while g.running() { g.begin(); ...draw...; g.end(); } g.close();` Draw: clear pixel rect frame_rect line circle text art. Input: `g.held(Key::left())`, `g.hit(' ')`. Time: `g.dt`. Collision: `Game::overlap(...)`. Sound (Jaric app): `g.sound("a.mp3")`. Esc ends the game.

## 6c. mujic: music
Install: `cnf install mujic`. Songs are in `~/music`.
```
mujic                       the player: up/down, Enter play, Space pause, n/p, left/right jump, l lyrics, g fetch, q quit
mujic catalog               free songs;   mujic get sneaky-snitch   fetch one
mujic get https://site/song.mp3 -n "My Song"      mujic find piano      mujic get archive:ID
mujic lyrics "My Song" -q "artist title"          lyrics with times, kept next to the song (My Song.lrc)
```

## 7. jpty
`jpty [-w COLS] [-h ROWS] PROGRAM args` runs a program on a pseudo terminal (so a shell or an editor sees a real terminal). It is what the Jaric app uses to start `jsh`.

## 7b. Small tools: watch, less, at, view, mixsf, denoise
`cnf install watch`, then `watch COMMAND` runs a command every 2 seconds on a screen of its own (`q` leaves, Space runs it now): `watch df -h`, `watch -n 0.5 date`, `watch 'ls | wc -l'`, `watch -c 3 COMMAND` (3 times, then stop), `watch -e COMMAND` (stop when the answer stays the same). `-n` is the time between runs here, not a dry run.

`cnf install less`, then `less FILE` or `COMMAND | less` reads a long text page by page: Space next page, `b` back, `j` / `k` a line, `g` / `G` top / end, `/text` search (`n` the next), `#` line numbers, `q` leave. `ls -l | less`.

`cnf install at`, then `at +10m COMMAND` or `at 18:30 COMMAND` runs a command later in the background: `at -l` the jobs, `at -c 1` the output, `at -d 1` cancel, `at --clear`. The clock is UTC plus `~/.config/exshell/utc_offset` (minutes; Thailand 420).

`cnf install view`, then `view FILE` opens a file with the tool for its kind: a picture or a PDF in `image`, a video in `jvp4`, a song in `mujic`, a text in `less`; `view -x FILE` shows the bytes, `view FOLDER` the names, `view -k FILE` only the kind.

For a recorded voice (WAV files): `cnf install denoise mixsf`. `denoise take.wav -o clean.wav` cuts the rumble of wind (`--wind 150`), the mains hum (`--hum 50`) and steady hiss (`--reduce 12`). `mixsf -o show.wav clean.wav song.wav -v 1,0.3 --duck --fade-out 3` mixes the voice over a song that gets quieter while you speak. `mixsf --info FILE` tells the rate and the length.

## 8. The app exshell
The screen, the keys bar, settings and keeping programs running: the [guide of exshell](https://github.com/C2k-studio/CMF-repo/blob/exshell/docs/GUIDE.md).
