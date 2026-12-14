# wget: download a file (the common words)

For scripts and habits that use `wget`: this forwards to [cgate](../cgate/README.md), which does the real work and checks TLS.

```
wget URL              save as the name in the URL
wget -O FILE URL      save as FILE
wget -q URL           no progress
wget -P DIR URL       save into DIR
```

No resume (`-c`) and no recursive download. For everything cgate can do: `cgate --help-all`.

## Install
```
cnf install wget
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s wget     # with curl
```

## A short lesson
1. `wget https://example.com/file.txt` saves `file.txt`.
2. Choose the name: `wget -O out.txt https://example.com/file.txt`.

## Build
```
sh build.sh            # needs cgate installed to actually download; JCMP=path chooses the compiler
sh test.sh
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
