# unzip: open a .zip file (the common words)

Forwards to [zipj](../zipj/README.md)'s own `unj`.

```
unzip FILE.zip            into this folder
unzip FILE.zip -d DIR     into DIR
unzip -l FILE.zip         only list
```

## Install
```
cnf install unzip
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s unzip
```

## A short lesson
1. `unzip archive.zip` opens it here.

## Build
```
sh build.sh            # needs zipj installed to actually open a file; JCMP=path chooses the compiler
sh test.sh
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
