# watch: run a command again and again

```
watch df -h                  every 2 seconds, on a screen of its own; q or Esc leaves, Space runs it now
watch -n 0.5 date            -n: seconds between runs (0.1 or more; here -n is the time, not a dry run)
watch 'ls | wc -l'           one word with a pipe or && is run by jsh
watch -t COMMAND             no title line
watch -c 3 COMMAND           run it 3 times, then stop (no screen of its own: for scripts and pipes)
watch -e COMMAND             stop when the answer is the same twice in a row
```
The first line says `Every 2.0s: COMMAND` and the time (UTC). The error output of the command is shown with its output. A long line is cut to the width of the screen; what does not fit in the height is not shown. Without a terminal (a pipe, a script) the command runs once, or as often as `-c` says, and the answers follow each other as plain text.

## Install
```
cnf install watch
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s watch     # with curl 
```
Both check the SHA-256 of the file before anything is installed. Update later with the same command.

## A short lesson
1. `watch date`: the clock changes every 2 seconds. `q` leaves.
2. `watch -n 1 'ls -l | tail -3'`: the last three files of the folder, every second; make a file in another tab and see it come.
3. `watch -e -n 5 'ls downloads'`: stops when nothing new comes.

## Build
```
sh build.sh            # JCMP=path chooses the compiler
sh test.sh             # needs python3 for the screen test
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
