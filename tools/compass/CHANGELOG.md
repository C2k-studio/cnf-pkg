# compass changelog

## Unreleased
* **Changed: the radar is not hazy and white in the app cmf any more**: while the picture is drawn over itself the program asks the app for no glow on new letters (`OSC 7777;glow;off`, library anim 0.9.0); it gives it back when the picture is gone.

## 0.1.1
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.0
* **Added: the first release.** `compass`: the radar with N E S W turning with the phone, the way in words and degrees; `compass --once`.
