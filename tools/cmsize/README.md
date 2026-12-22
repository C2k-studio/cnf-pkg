# cmsize: compress and make archives

One tool for what `zipj`, `unj`, `tarj` and `gzj` did (they are the old names, kept for three releases), and for our own file **`.char`**.

```
cmsize pack OUT FILES...     make an archive; the kind comes from the name of OUT
cmsize open FILE [-o DIR]    open one (-f: into a folder named like the file; a zip takes -p PASSWORD)
cmsize list FILE             the names inside
```
Kinds: `.zip` (folders, a password, deflate), `.tar`, `.tar.gz` / `.tgz`, `.gz` (one file), `.char`.

## .char (designed by the AI at the request of the owner, who chose the name; adjustable)
Our own file: the container of design 45 (`.cpk`) with the magic `CHR1`, every file deflated when that makes it smaller, the SHA-256 of every file in the table and one SHA-256 at the end. A damaged or cut file is refused; a path that goes out of the folder is refused. The layout is in `charfile.j`. `.cpk` (the package file of `cnf`) is the same container without compression.

## Old names
Started as `zipj`, `unj`, `tarj` or `gzj` the program acts as before (`tar` and `unzip` forward to it). `cnf install cmsize` gets it. Parts: `zpart.j` (zip), `tpart.j` (tar, gzip), `zipcore.j`, `charfile.j`. MPL-2.0.

## Install
```
cnf install cmsize
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s cmsize     # with curl
```

## A short lesson
1. `cmsize --help` shows every word of the tool.
2. `cmsize --version` prints the version.
3. `cmsize --words` lists the words for completion.

License: MPL-2.0.
