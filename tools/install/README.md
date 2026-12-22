# install

Copy files and set their mode like GNU install: `-m MODE` (octal, default 755), `-d` make folders, `-D` make the folders above DEST, `-t DIR`, `-v`. A running program can be replaced (the old file is unlinked first); the umask does not narrow the mode.
Not done: -o -g -p -s -C (owner, group, times, strip, compare); a symbolic mode (u+x).

Test: `sh test.sh` (GNU install on 17 cases: files, modes, exit codes and -v text equal).

License: MPL-2.0.

## Install
```
cnf install install
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s install     # with curl
```

## A short lesson
1. `install -m 755 prog ~/bin/prog` copies and sets the mode.
2. `install -d -m 700 dir/sub` makes the folders.
3. `install -D f out/a/b/f` makes the folders above the file first.
