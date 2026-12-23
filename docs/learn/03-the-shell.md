# 03 The shell

For: a person who has typed commands before. Assumes `cmsh` (the shell of Chemora OS; `jsh` is the old name). Back to [the index](README.md).

A loop, a variable and a calculation (run with `cmsh -c '...'` or type them):
```
for f in a b; do echo "$f.txt: $(cat $f.txt)"; done
# a.txt: hello
# b.txt: world
n=3; echo $((n*n))              # 9
```
Rules that work like `bash`: quotes, `$(cmd)`, `{ ...; }` and `( ... )`, `read`, `case`, here-documents, `exec 3>file` and `>&3`, `trap`. The test `tools/cmsh/test_posix.py` compares 103 scripts with `bash` and they must give the same output and exit code.
