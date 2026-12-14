# Messages and what to do

First: `cnf update`, then `cnf restart` (or open the app again). Many problems are fixed in a newer version. [ภาษาไทย](th/ERRORS.md)

| You see | Why | Do this |
|---|---|---|
| `jsh: NAME: command not found` | the tool is not installed | Tab takes the proposal, or `cnf install NAME` |
| `jsh: claude: command not found` | jsh older than 0.16.2, or (before 0.16.3) `node` or the program is missing | `cnf update`, `cnf restart`; then read the new message |
| `jsh: NAME: it needs node, which cannot be started here` | nodejs is not installed (after a new install of the app) | `cnf install nodejs` |
| `jsh: NAME: ... is a link to a file that is not there` | the program was removed, its link stayed | install it again (Claude Code: `npm install -g @anthropic-ai/claude-code@2.1.112`) |
| `sh: .../usr/bin/claude: No such file or directory` (from `npm exec`) | `npm exec` uses the system `sh`, which cannot start such a script | type `claude` itself |
| `Cannot find module 'npm-bundled'` | `ex` older than 0.16.2 unpacked nodejs wrongly | `cnf update`; if it stays: `cnf unstall nodejs`, `cnf install nodejs` |
| `ascode: Claude Code is not part of ascode` | `claudecode` and `ascode login` were taken out (ascode 0.7.0) | type `claude` itself; in ascode choose another provider: `ascode setup` |
| `No suitable shell found` (Claude Code) | Claude Code needs bash or zsh | `cnf install bash`, then the settings in [CLAUDE-CODE.md](CLAUDE-CODE.md) |
| `the library of jcmp was not found` | old names: the compiler is now `jexcmp` | `cnf update`, `cnf install jexcmp` |
| `curl: inaccessible or not found` at `jexcmp -update` | an old compiler | `cnf update jexcmp` |
| `library not found` while compiling | the library is not downloaded | `jex install NAME` (`jex list` shows the names) |
| `a new String cannot be made on the right of && or \|\|` | a rule of the compiler | put the value in a variable first |
| `permission denied` for a program in `u:/` | the shared storage of Android cannot run programs | copy it to `f:/` and run it there |
| `this file is not a program that this phone can run` | built for another system | get the ARM64 version, or run it in `simucli` |
| `Cannot bind netlink socket` | Android forbids it | use `ip addr` |
| Claude Code: the screen flashes (red) and scrolls fast, when you scroll or the keyboard opens | it draws the whole talk again, and the terminal showed it half done | `cnf app update` (0.1.111 or newer), `export TERM_PROGRAM=contour` in `~/.jshrc`, `cnf restart`. Still there: type `/tui fullscreen` in Claude Code |
| anything else | | `cnf doctor`, then report it |

## Report a problem
Email **jaomiwai@gmail.com** or **xinhe1212@gmail.com** with:
1. the command you typed, and the whole message (copy the text, or a picture of the screen);
2. the output of `cnf doctor` and `ex --version`;
3. the phone and the Android version.

**Never send** passwords, API keys, login codes or tokens (look at what you copy before you send it).
