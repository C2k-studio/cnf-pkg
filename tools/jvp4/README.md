# jvp4: a video player made only of Jex

The owner's rule: the player and its decoders are written by us, in Jex (no codec of Android, no library of C). Today: `jvp4 info FILE` reads an mp4 / mov file and tells what is in it. The decoders come in steps (see `docs/jvp4-plan.md` of the Jaric documents): the container, then H.264, then AAC, then the picture and the sound in the Jaric app (`gfx` and a PCM channel), then mkv / webm and more codecs.

```
jvp4 play movie.mp4     in exshell: plays it in a floating window; pause | resume | stop
jvp4 play song.mp3      in exshell: a window of the song: its name, the time, a bar (touch it to go there), buttons -10 s, pause / play, stop, +10 s; keys: space, Left / Right, q
jvp4 info movie.mp4     container, length, every track (codec, size, frames per second, sound format)
jvp4 --version | --help
```
License: MPL-2.0. Build: `JCMP=path sh build.sh` (jexcmp 1.1.0.0 or newer). Test: `sh test.sh` (needs python3 to make a small mp4).

## Install
`play`, `pause`, `resume` and `stop` need the app exshell. The film window with its time bar is in exshell 0.1.119 or newer, which is not released yet; the released app (0.1.114) plays only the sound.
```
cnf install jvp4
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s jvp4     # with curl 
```
In jsh: `cnf install jvp4`. Both check the SHA-256 of the file before anything is installed. Update later with the same command.

## A short lesson
1. Check the file: `jvp4 info movie.mp4` shows the tracks, the size, the length and the codecs.
2. `jvp4 play movie.mp4` plays it in exshell (with the player of Android for now); our own player (decoders for the picture and the sound, all written in Jex) is built step by step.
3. In the film: tap = pause, slide or drag the bar = move in time, two taps = 15 seconds, hold = twice the speed.
