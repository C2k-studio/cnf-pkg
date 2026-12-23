# 01 First steps

For: a beginner. Assumes the app cmf or Termux with `cnf` installed (see [install](../install/README.md)). Next: [02-files](02-files.md).

Every tool answers three questions the same way:
```
dd --version            # dd 0.1.0
dd --help               # what it does, in lines of at most 38 columns
dd --words              # the words of the tool, one per line (for completion)
```
A wrong word is an error with exit code 2, and the tool says which word it expected.

Get a tool and look at the catalog:
```
cnf search dd           # the tools whose name or text holds "dd" (dd, and others that say it)
cnf install dd          # asks y/n; -y does not ask
cnf tools               # everything, by group, A to Z
```
Every list that `cnf` prints is in alphabetical order, capitals or not.
