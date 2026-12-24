# compass changelog

## Unreleased
* **Added: `compass completion bash|zsh`**: the script that completes the commands and flags of `compass` from `compass --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 4 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.4
* **Changed: the lines of `compass --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.3
* **Fixed: a program that waits for the app ends when the session dies** (the terminal is closed) instead of hanging (library exapi 0.1.5: a request to the app watches the terminal). `tools/_gh/check_ctrlc.py` checks Ctrl-C and a dead session on 16 commands: all end within 3 s and leave no process behind.

## 0.1.2
* **Changed: the radar is not hazy and white in the app cmf any more**: while the picture is drawn over itself the program asks the app for no glow on new letters (`OSC 7777;glow;off`, library anim 0.9.0); it gives it back when the picture is gone.

## 0.1.1
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.0
* **Added: the first release.** `compass`: the radar with N E S W turning with the phone, the way in words and degrees; `compass --once`.
