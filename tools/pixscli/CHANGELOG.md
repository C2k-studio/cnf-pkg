# Changelog of pixscli

## Unreleased
* **Added: `render --look hd2d`** (a shadow under each model, glow, a blurred distance, dark corners: the engine's new `Fx`), the engine pix2d with the smooth turn, the `.vox` reader and the PNG writer is in `lib/` (it was already in 0.2.0; now with the HD-2D effects).

## 0.2.0
* **First release in cnf** (`cnf install pixscli`): the tool of the engine `pix2d` as a project of its own; the engine source is copied into `lib/` so that it builds with `sh build.sh`; see the repository pix2d-sfxss of the author for the history.
