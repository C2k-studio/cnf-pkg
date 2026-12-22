# beam: send a file on the network

```
beam send FILE          wait for one device; prints:  beam get ADDRESS:PORT/TOKEN
beam get CODE           take the file into this folder (-d DIR; -f replaces a file that is there)
beam send -p PORT -t SEC FILE     a port, how long to wait (120)
```
One file, one transfer, a code that works once. The size and the sha256 are checked. Nothing is encrypted: use it on a network you trust. License: MPL-2.0. Test: `sh test.sh`.

## Install
```
cnf install beam
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s beam     # with curl
```

## A short lesson
1. `beam --help` shows every word of the tool.
2. `beam --version` prints the version.
3. `beam --words` lists the words for completion.
