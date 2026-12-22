# afsicli changelog

## 0.1.0
- New tool: `scan` (afsicli.jex: scan_dir, read_flac, read_id3, read_wav; writes library.tsv with path, title, artist, album, seconds, format, size), `list`, `play`, `mode`, and a line menu (menu: number, /search, m, n, p, q) that plays through `mujic` (play: terminal, or popup = `-b` + OSC 7777 window).
- test_scan.py: fixtures built from the FLAC/ID3/RIFF specs; 14 checks.
