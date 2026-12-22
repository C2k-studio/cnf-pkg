# install

Copy files and set their mode like GNU install: `-m MODE` (octal, default 755), `-d` make folders, `-D` make the folders above DEST, `-t DIR`, `-v`. A running program can be replaced (the old file is unlinked first); the umask does not narrow the mode.
Not done: -o -g -p -s -C (owner, group, times, strip, compare); a symbolic mode (u+x).

Test: `sh test.sh` (GNU install on 17 cases: files, modes, exit codes and -v text equal).
