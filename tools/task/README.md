# task (was top)

The running programs: by cpu, memory, pid, time, name or threads; as a list, live on a screen of its own, as a tree, as JSON. Designed with the owner (docs/design/48-top-commands.md of the compiler repository), in the shape of `gh`: **core / command / flag**.

```
top                      live, on a screen of its own (q leaves; the screen you had comes back)
top list                 one list and out (the cpu is measured twice, 0.3 s apart: real numbers)
top watch  -i 5          the list again and again, no screen of its own
top info PID             one program in full: command, parent, children, user, memory, threads, folder, file, open files
top kill PID... [-y]     end programs (asks first; -s TERM|KILL|INT|HUP)
top help [COMMAND]       the page of a command  (also  top COMMAND --help)
```

## Flags (list, watch, live)
| Short | Long | Meaning |
|---|---|---|
| `-s` | `--sort KEY` | `cpu` (default) `mem` `pid` `time` `name` `threads`; `-r` / `--reverse` turns it round |
| `-f` | `--filter TEXT` | only names (or the command) that hold TEXT, or that PID |
| `-u` | `--user NAME` | only that user |
| `-n` | `--count N` | only the first N rows |
| `-i` | `--interval SEC` | seconds between lists (default 2) |
| `-b` | `--busy` | only the programs that use cpu now |
| `-t` | `--tree` | **depth first (DFS)**: every program under its parent, children indented (`|-` `` `- ``) |
| | `--bfs` | with the tree: by levels (all the children of the first level, then the next level) |
| `-l` | `--links` | show the parent (PPID) |
| `-w` | `--wide` | the whole command, not cut |
| | `--json` | the list as JSON (pid ppid user state cpu mem rss_kb virt_kb threads ticks name command) |
| `-q` | `--quiet` | no title lines |
| `-y` | `--yes` | do not ask (kill) |

## Keys (live)
Up / Down / PageUp / PageDown / Home / End choose; `c m p t n h` sort by cpu / mem / pid / time / name / threads (the same key again turns the order round); `T` tree (DFS, shows the parent), `B` tree by levels; `l` links; `b` busy; `w` wide; `/` find by a part of the name (Enter keeps it, Esc clears); `Enter` or `i` the info of the chosen program; `k` end it (asks y / n); space pauses; `q` leaves.

## What changed from 0.3 (2026-12-14)
* **Names you can read:** the name of the program comes first (`python3 echo_server.py`, not the start of a long path); a program that only starts another (`node`, `python3`, `ld.so`, `sh`, `proot` ...) shows the program it starts; a long name loses its middle (`abc~xyz`); `-w` shows the whole command.
* **A narrow screen** (under 60 columns): `PID %CPU %MEM NAME`; a wide one has the full table. The head is two aligned lines.
* **The cpu is real** (it was 0.0 for every program in the first list: the time was read from `/proc/uptime`, which Android may not let a program read).
* **Commands, not flags:** `top -n 1` is `top list` now, `top -d N` is `top -i N` (the old forms work and say the new one).
* `top --words` lists the words for the shell (design 46).

Android shows only your own programs. License: MPL-2.0.

## Install
```
cnf install top
```

## A short lesson
1. `task` shows the busiest programs; `q` leaves.
2. `top list -s mem -n 10` the ten that use most memory.
3. `top list -t` the programs as a tree: who started whom. `top info PID` tells all about one.
4. `top kill PID` ends one (it asks first).

## Services
`task service` lists the programs that run on their own (a daemon started with `&` or `nohup`, nginx, sshd, a test server that was left running): name, pid, sockets, memory, how long, command. `task service nginx` shows one in full, `task service --all` adds every program with a socket, `--json` for scripts. To end one: `task kill PID`.

## Install
```
cnf install task
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s task     # with curl
```
