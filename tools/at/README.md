# at: run a command later

```
at +10m COMMAND          in 10 minutes  (+30s  +10m  +2h  +1d)
at 18:30 COMMAND         at 18:30: the next time the clock shows it
at -l                    the jobs: number, when, state, command
at -c 1                  what job 1 said (its output)
at -d 1                  cancel job 1
at --clear               take the finished jobs out of the list
```
A job waits in a small program of its own in the background and runs the command with jsh when the time comes; the output goes to a file you read with `at -c`. States: `waiting`, `running`, `done`, `failed N` (the exit code), `lost` (the phone was restarted while it waited: a job does not survive a restart).

## The clock
The time is UTC plus the minutes in the variable `UTC_OFFSET` or in the file `~/.config/exshell/utc_offset` (Thailand: `420`). The app will write that file when it has its choice of region; until then set it by hand: `echo 420 > ~/.config/exshell/utc_offset`.

## Commands
| Command | What it does |
|---|---|
| `at TIME COMMAND...` | make a job; `TIME` is `+30s`, `+10m`, `+2h`, `+1d` or `HH:MM` |
| `at -l` | list the jobs |
| `at -c N` | show the output of job N |
| `at -d N` | cancel job N |
| `at --clear` | forget the jobs that are over |

The jobs are in `~/.local/share/at/` (`AT_DIR` names another folder).

## Install
```
cnf install at
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s at     # with curl 
```
Both check the SHA-256 of the file before anything is installed. Update later with the same command.

## A short lesson
1. `at +1m echo hello`: it says `job 1 at 12:31:00: echo hello`.
2. `at -l` shows it waiting; after a minute it is `done`.
3. `at -c 1` shows `hello`. `at --clear` empties the list.

## Build
```
sh build.sh            # JCMP=path chooses the compiler
sh test.sh
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
