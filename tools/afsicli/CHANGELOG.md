# afsicli changelog

## 0.2.1
- scan_dir: a file name with a tab or a new line is left out and counted (it broke the tab-separated library: the path field). test_scan.py: a file named bad<tab>name.mp3.

## 0.2.0
- Clips (mp4 mov m4v mkv webm avi) are scanned, listed and played with `afengine play FILE` (afsicli.jex: is_video, play); songs keep going through mujic (afengine inside). test_scan.py: a clip row and a pretend afengine.

## 0.1.0
- New tool: `scan` (afsicli.jex: scan_dir, read_flac, read_id3, read_wav; writes library.tsv with path, title, artist, album, seconds, format, size), `list`, `play`, `mode`, and a line menu (menu: number, /search, m, n, p, q) that plays through `mujic` (play: terminal, or popup = `-b` + OSC 7777 window).
- test_scan.py: fixtures built from the FLAC/ID3/RIFF specs; 14 checks.
