# Changelog

## 0.1.2
* **Changed: the lines of `data --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.1
* **Added: `data join A B --on COL [--left]`** (two tables by a column; the other columns of B follow; a name that is in A too gets _2; `--left` keeps the rows of A that B does not have).

## 0.1.0
* The first version (name OK by the owner 2026-12-19; designed by the AI, adjustable): show head tail cols count where pick sort top uniq sum avg min max median stats group convert. The input is a csv, tsv, json array of objects or json lines (found by itself) from a FILE or the pipe; a quoted cell with a comma stays one cell; the empty cells are left out of the numbers. `join` comes later.
