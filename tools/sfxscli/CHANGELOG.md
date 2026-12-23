# Changelog of sfxscli

## Unreleased
* **Changed: the engine sfxss 0.4.0 in `lib/`**: the `.trk` format has a `sine` wave (`inst sn: sine vol=80 env=...`); master gain, limiter and stereo pan exist in the engine (the tool renders mono); a song `examples/sine_scale.trk`.

## 0.1.0
* **First release in cnf** (`cnf install sfxscli`): the tool of the engine `sfxss` as a project of its own; the engine source is copied into `lib/` so that it builds with `sh build.sh`; see the repository pix2d-sfxss of the author for the history.
