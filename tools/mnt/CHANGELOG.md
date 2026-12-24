# mnt changelog

## 0.1.2
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.1
* **Added: `mnt completion bash|zsh`**: the script that completes the commands and flags of `mnt` from `mnt --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 6 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.0
* **Added:** the first release (the name `mnt` is the owner's, from the list of 2026-12-22): `mnt` lists the mounts of /proc/mounts (target, source, type, options), `mnt PATH` names the mount that holds a path (the longest target that is a parent; of two on the same target, the later one), `-t TYPE`, `-r` (no header, tabs), `-f FILE`. A name with \\040 is read as a space. It only reads. A link in PATH is not followed. Exit 0 found, 1 nothing found, 2 wrong words. Test: a hand-written mounts file (`test.sh`).
