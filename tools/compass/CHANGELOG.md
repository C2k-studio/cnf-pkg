# compass changelog

## Unreleased
* **Fixed: a program that waits for the app ends when the session dies** (the terminal is closed) instead of hanging (library exapi 0.1.5: a request to the app watches the terminal). `tools/_gh/check_ctrlc.py` checks Ctrl-C and a dead session on 16 commands: all end within 3 s and leave no process behind.

## 0.1.2
* **Changed: the radar is not hazy and white in the app cmf any more**: while the picture is drawn over itself the program asks the app for no glow on new letters (`OSC 7777;glow;off`, library anim 0.9.0); it gives it back when the picture is gone.

## 0.1.1
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.0
* **Added: the first release.** `compass`: the radar with N E S W turning with the phone, the way in words and degrees; `compass --once`.
