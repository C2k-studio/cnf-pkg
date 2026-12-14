# mixsf: mix sounds into one

```
mixsf -o show.wav voice.wav song.wav                  mix them (as long as the longest)
mixsf -o show.wav voice.wav song.wav -v 1,0.2         the volume of each file (0.2 = quiet)
mixsf -o show.wav voice.wav song.wav -s 0,4           the second where each file starts (the song starts at 4 s)
mixsf -o show.wav voice.wav song.wav --duck           the song gets quieter while the voice speaks (--duck 0.2: how quiet)
mixsf -o show.wav voice.wav song.wav --fade-in 1 --fade-out 3
mixsf -o show.wav voice.wav song.wav --norm           the loudest place is 0.89 of the top
mixsf --info voice.wav song.wav                       rate, channels, length, the loudest place
```
For a video with a voice and music: put the voice first, the song second, `--duck` and `-v 1,0.3` keep the voice clear.

## Commands
| Option | What it does |
|---|---|
| `-o FILE` | the new sound: a 16 bit WAV, the rate of the first file, stereo when one of the files is stereo |
| `-v 1,0.25` | the volume of each file, in the order of the files (1 = as it is) |
| `-s 0,2.5` | the start of each file in seconds |
| `--duck [LEVEL]` | the files after the first are made quieter (LEVEL, default 0.3) while the first one is loud; it goes down in 0.05 s and comes back in 0.4 s |
| `--fade-in S`, `--fade-out S` | the whole mix rises from silence / falls to silence |
| `--norm` | the loudest place becomes about -1 dB (0.89) |
| `--info FILE...` | only say what is in the files |

Files of another rate are fitted to the rate of the first file (a straight line between two samples). A mono sound is put in both channels of a stereo mix. **If the sum is louder than the top, the whole mix is made quieter and the tool says so**, so a loud place is never cut (cut sound crackles).

**What is read:** WAV with plain PCM (8, 16, 24, 32 bit) or float (32 bit), mono or stereo. mp3, m4a and other compressed sounds are not read yet: turn them into WAV first (a decoder for them is not part of this tool).

## Install
```
cnf install mixsf
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s mixsf     # with curl 
```
Both check the SHA-256 of the file before anything is installed. Update later with the same command.

## A short lesson
1. `mixsf --info voice.wav song.wav`: the rate and the length of each.
2. `mixsf -o show.wav voice.wav song.wav -v 1,0.25`: the song at a quarter of its volume under the voice.
3. Add `--duck --fade-out 3`: the song is lower still while you speak and ends softly.

## Build
```
sh build.sh            # JCMP=path chooses the compiler
sh test.sh             # needs python3: it makes tones, mixes them and measures the result
```
`wav.j` is the same file as in the tool `denoise` (the test checks it).

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
