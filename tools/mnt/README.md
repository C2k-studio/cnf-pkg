# mnt: what is mounted where

```
mnt                  every mount: target, source, type, options
mnt PATH             the mount that holds PATH (a link is not followed: give the real path)
mnt -t tmpfs -r      one type; no header, tabs between the columns (for scripts)
mnt -f FILE          read FILE (the form of /proc/mounts) instead
```
It only reads; it does not mount. License: MPL-2.0. Test: `sh test.sh`.

## Install
```
cnf install mnt
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s mnt     # with curl
```

## A short lesson
1. `mnt --help` shows every word of the tool.
2. `mnt --version` prints the version.
3. `mnt --words` lists the words for completion.
