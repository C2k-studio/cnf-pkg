# multi

Terminal sessions that stay alive in the background. Start a program (a shell, a build, a server, a download) in a session, leave it, come back later from the same terminal or another one, even after you closed the screen you started it on.

```
multi new               a session with your shell, and you are in it
multi new -d -s build make -j4       a session named build, left in the background
multi ls                the sessions
multi attach build      go to it (Ctrl-B d leaves it; it goes on)
multi send -n build ls  type "ls" and Enter into it
multi log build         what it printed lately (-r: with the terminal codes)
multi kill build        end it
```

Inside a session: **Ctrl-B d** leaves it, **Ctrl-B Ctrl-B** sends a Ctrl-B to the program. A session ends by itself when its program ends.

This is stage M0.1 of the plan: one window in a session. Next: several windows with a status line (M0.2), then split screens (M0.3). A session is a small program that holds the terminal of your program (a pseudo terminal) and keeps the last 64 KB of its output; a socket in `~/.local/share/multi/` is how you reach it. License: MPL-2.0.

## Install
```
cnf install multi
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s multi     # with curl
```

## A short lesson
1. `multi new -s work` starts a session with your shell.
2. Press Ctrl-B then d to leave it.
3. `multi ls` lists it, `multi attach work` goes back.
