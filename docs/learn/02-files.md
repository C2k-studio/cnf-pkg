# 02 Files

For: a beginner who did lesson 01. Assumes `dd`, `install` and `ar` are installed (`cnf install dd install ar`). Next: [03-the-shell](03-the-shell.md).

Copy four blocks of 1 KB from nothing (the report goes to the error output):
```
dd if=/dev/zero of=z.bin bs=1k count=4
# 4+0 records in
# 4+0 records out
# 4096 bytes (4.1 kB, 4.0 KiB) copied, 0.002 s, 2.0 MB/s
```
`4+0` is four whole blocks and no part block. `ls -l z.bin` shows 4096 bytes.

Put a file in a folder with a mode (the owner may run it, others may read it):
```
echo hello > a.txt
mkdir bin
install -m 755 a.txt bin/a      # the mode of bin/a is 755
```
Pack files in one archive and look inside:
```
echo world > b.txt
ar rc lib.a a.txt b.txt
ar t lib.a                      # a.txt   b.txt (one per line)
ar p lib.a b.txt                # world
```
`ar x lib.a b.txt` takes one file out again.
