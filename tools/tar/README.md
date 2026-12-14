# tar: pack and open .tar files (the common words)

Forwards to [tarj](../tarj/README.md).

```
tar -xf FILE [-C DIR]     extract
tar -tf FILE              list
tar -cf OUT.tar FILES...  make an archive
tar -czf OUT.tar.gz F...  make one, also gzipped
```

## Install
```
cnf install tar
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s tar
```

## A short lesson
1. `tar -xf archive.tar` opens it here.

## Build
```
sh build.sh            # needs tarj installed to actually pack/open; JCMP=path chooses the compiler
sh test.sh
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
