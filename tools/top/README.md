# top

The running programs by CPU or memory. Live, on a screen of its own: when you leave with `q`, the screen you had comes back.

```
top            live (c: by cpu, m: by memory, p: by pid, q: leave)
               Up / Down choose a program, / find by a part of the name (Esc clears), k end it (asks y / n)
top -n 1       one list
top -d 5       a list every 5 seconds
```

Android shows only your own programs. License: MPL-2.0.

## Install
```
cnf install top
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s top     # with curl
```

## A short lesson
1. `top` shows the busiest programs.
2. Press `q` to leave.
