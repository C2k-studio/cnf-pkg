# mnt changelog

## 0.1.0
* **Added:** the first release (the name `mnt` is the owner's, from the list of 2026-12-22): `mnt` lists the mounts of /proc/mounts (target, source, type, options), `mnt PATH` names the mount that holds a path (the longest target that is a parent; of two on the same target, the later one), `-t TYPE`, `-r` (no header, tabs), `-f FILE`. A name with \\040 is read as a space. It only reads. A link in PATH is not followed. Exit 0 found, 1 nothing found, 2 wrong words. Test: a hand-written mounts file (`test.sh`).
