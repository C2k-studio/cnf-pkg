# mnt: what is mounted where

```
mnt                  every mount: target, source, type, options
mnt PATH             the mount that holds PATH (a link is not followed: give the real path)
mnt -t tmpfs -r      one type; no header, tabs between the columns (for scripts)
mnt -f FILE          read FILE (the form of /proc/mounts) instead
```
It only reads; it does not mount. License: MPL-2.0. Test: `sh test.sh`.
