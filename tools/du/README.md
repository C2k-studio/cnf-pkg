# du

How much room folders and files take. Part of cnf-pkg: `cnf install du`.

    du              a size for every folder below
    du -sh DIR      one total, like 4.2M
    du -t -h DIR    the biggest first
    du -d 1 DIR     only one level

The size is the length of the files (not disk blocks); links are not followed. Licence MPL-2.0.

## Install
```
cnf install du
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s du     # with curl
```

## A short lesson
1. `du -sh .` gives the size of this folder.
2. `du -t -h -d 1 .` shows what is biggest, one level deep.

**License:** Mozilla Public License 2.0.

**0.2.0:** `du` now counts the room on the disk (blocks), like POSIX / GNU `du`; `-b` / `--apparent-size` is the length; `-c`, `-x`, `-k`, `-m`, `--max-depth=N`. A hard link counts once; a symbolic link counts nothing.
