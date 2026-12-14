# denoise: take the wind, the hum and the hiss out of a recording

```
denoise voice.wav -o clean.wav                       the usual: the rumble of wind below 100 Hz is cut, steady noise is 12 dB lower
denoise walk.wav -o walk2.wav --wind 150             a stronger cut of the wind rumble
denoise room.wav -o room2.wav --hum 50               the hum of the mains (50 Hz; 60 Hz in some countries) and its higher tones
denoise room.wav -o room2.wav --reduce 18 --profile 0,0.5   the steady noise 18 dB lower; the noise alone is the first half second
```
Made for a voice recorded outside: the wind, and a fan or a hiss in a room. It works on WAV files.

## Commands
| Option | What it does |
|---|---|
| `-o FILE` | the new sound (16 bit WAV, the same rate and channels) |
| `--wind HZ` | cut all that is below HZ with a filter of the fourth order. Default 100. A voice has its power above 100 Hz, so 100 to 150 keeps the voice and loses the rumble. `--wind 0` = off |
| `--hum 50` or `--hum 60` | cut the hum of the mains and its higher tones (100, 150 ...) with narrow notches |
| `--reduce DB` | make **steady** noise DB quieter (default 12; 0 = off). The noise is learned from the quietest tenth of the sound, or from the part you name with `--profile` |
| `--profile S,L` | the noise alone is at second S, L seconds long (stay quiet for half a second at the start of a recording: that is the best profile) |

## What it can and cannot do
* The **rumble of wind** (low, below 150 Hz) is cut well by `--wind`; this is most of what wind does to a microphone.
* **Steady** noise (hiss, a fan, a hum) is taken out by `--reduce` (spectral subtraction: the noise of the quiet parts is taken away from every part). A little of it stays, and a strong setting makes a voice sound a bit thin: try 12, then 18.
* **Gusts** that have high sounds too, a car passing, music in the background: not removed; that needs a different kind of tool (not yet).
* The voice is not changed by `--wind` above its low tones. The tool says the loudest place before and after.
* A recording of up to about 10 minutes is fine (it is kept in memory). Only WAV is read: an mp3 or an m4a must be turned into WAV first.

## Install
```
cnf install denoise
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s denoise     # with curl 
```
Both check the SHA-256 of the file before anything is installed. Update later with the same command.

## A short lesson
1. Record the voice and keep quiet for half a second at the start.
2. `denoise take1.wav -o take1c.wav --profile 0,0.5` and listen.
3. If the wind is still there: `--wind 150`. If the hiss is still there: `--reduce 18`.
4. Put it under music with `mixsf` (`mixsf -o show.wav take1c.wav song.wav --duck`).

## Build
```
sh build.sh            # JCMP=path chooses the compiler
sh test.sh             # needs python3: it makes a tone with rumble, hum and hiss, cleans it and measures the result
```
`wav.j` is the same file as in the tool `mixsf` (the test checks it).

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
