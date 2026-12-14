# Claude Code in exshell (no proot)

Claude Code is a program of Anthropic. It runs in exshell with the packages of `ex`. You need your own account or API key of Anthropic.

## Where it comes from, where it is, what for
| | |
|---|---|
| From | **Anthropic** (not a part of exshell or cnf-pkg; its own terms and your own account). Installed by npm: `@anthropic-ai/claude-code@2.1.112` |
| Program | `$PREFIX/lib/node_modules/@anthropic-ai/claude-code/` (command `claude`) |
| Your settings and history | `~/.claude/` (keep it private) |
| What for | writing, building and fixing programs on the phone itself, and learning |

### Tell it where it is
Claude Code reads `~/.claude/CLAUDE.md` at the start. This one explains exshell to it (origin, folders, shell, tools, purpose):
```
mkdir -p ~/.claude
cgate -o ~/.claude/CLAUDE.md https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/docs/claude/CLAUDE.md
```
(`cnf install cgate` if it is missing. If you already have that file, the command replaces it: keep a copy.) The text: [claude/CLAUDE.md](claude/CLAUDE.md).

## Install (once)
```
cnf update                      # jsh 0.16.2 or newer, ex 0.16.2 or newer
cnf install nodejs              # node and npm
cnf install bash                # Claude Code needs bash or zsh (jsh cannot take its place)
mkdir -p $PREFIX/tmp
npm install -g @anthropic-ai/claude-code@2.1.112
```
If `nodejs` was installed before ex 0.16.2, install it again: `cnf update`, or `cnf unstall nodejs` and `cnf install nodejs`
(an older `ex` wrote long file names cut short, and npm said `Cannot find module 'npm-bundled'`).

## Settings
Put these lines in `~/.jshrc` (`nano ~/.jshrc`), then `cnf restart`:
```
export TMPDIR=$PREFIX/tmp
export CLAUDE_CODE_TMPDIR=$PREFIX/tmp
export SHELL=$PREFIX/bin/bash
export CLAUDE_CODE_SHELL=$PREFIX/bin/bash
export DISABLE_AUTOUPDATER=1
export TERM_PROGRAM=contour
```
| line | why |
|---|---|
| `TMPDIR`, `CLAUDE_CODE_TMPDIR` | Android has no `/tmp`; Claude Code reads `CLAUDE_CODE_TMPDIR` first, so no proot is needed |
| `SHELL`, `CLAUDE_CODE_SHELL` | the shell that Claude Code uses for its commands |
| `TERM_PROGRAM=contour` | against flashing: Claude Code draws whole frames only for terminals it knows by name; exshell 0.1.111 and newer does it too |
| `DISABLE_AUTOUPDATER` | newer versions do not run on Android (below); an automatic update would break the install |

## Start
```
claude
```
The first time it asks you to log in. Use the screen of `claude` for this (not `claude auth login`, which has no place to type the code):
open the link in the browser, then paste the code the page shows at `Paste code here if prompted >` (it appears after a few seconds).
 `jsh` finds `node` for it by itself (the program starts with `#!/usr/bin/env node`).

## Why version 2.1.112
From 2.1.113 on, Claude Code is a ready-built program for Linux (glibc or musl), macOS and Windows; there is none for Android, and `npm` refuses it
(`Native binaries for linux-arm64-android are not available`). 2.1.112 is the last version that is plain JavaScript, so it runs on `node`. Newer ones
can run on Android only with a layer that lets Linux programs start (in Termux some community packages use `glibc-runner` for this); **exshell has no
such layer yet**. An old version does not get new features and fixes.

## When something is wrong
| message | do |
|---|---|
| `claude: command not found` | `cnf update` (jsh 0.16.2), or `node $PREFIX/lib/node_modules/@anthropic-ai/claude-code/cli.js` |
| `No suitable shell found` | `cnf install bash` and the two shell lines above |
| the search of files fails | `export USE_BUILTIN_RIPGREP=0` (the program inside the package is made for ordinary Linux); a system `rg` is then needed |
| `unable to get local issuer certificate` | `export SSL_CERT_FILE=$PREFIX/etc/tls/cert.pem` (jsh sets it by itself) |
| `EACCES` / `/tmp` errors | check the two temp lines: `echo $CLAUDE_CODE_TMPDIR` |

## In Termux
The same variable replaces proot there: `export CLAUDE_CODE_TMPDIR=$PREFIX/tmp`.

## What was checked (2026-12-01)
Checked: npm installs 2.1.112 and `claude --version` runs through `jsh`; the `bash` package installs and runs. **Not checked:** logging in
and a working session inside the app, and the file search.

---
Problems: **jaomiwai@gmail.com** or **xinhe1212@gmail.com** ([what to send](ERRORS.md#report-a-problem)).
