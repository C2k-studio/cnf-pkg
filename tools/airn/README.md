# airn

The work of the web, from the command line: ask a server, send data, show a folder to a browser, keep a log of the requests. The partners are
**mipo** (the browser: it only shows pages) and **airc** (the checks of a network and of its safety).

```
airn get URL [-i] [-H "Name: v"]    the answer of a server (-i: the head too; --no-follow: do not follow redirects)
airn post URL DATA                   send data (DATA, or @FILE; --json)
airn serve [FOLDER|FILE] [HOST] [PORT]   show a folder or a file to a web browser (this device only; --lan: the others too)
airn learn.html 127.0.0.1 8080       the same without the word serve
airn log [-n N] | log clear          the requests that were logged (--log FILE or AIRN_LOG=FILE; -v says them on the screen)
airn download URL                    save a file (the tool cgate)
```
`serve` gives GET and HEAD only; only this device reaches it unless `--lan` or another address is given, and nothing outside the folder is given out.

It was part of `mipo` before 0.4.0 (`mipo get`, `post`, `serve`, `download`). Install: `cnf install airn`. License: MPL-2.0.

## Install
```
cnf install airn
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s airn     # with curl
```

## A short lesson
1. `airn --help` shows every word of the tool.
2. `airn --version` prints the version.
3. `airn --words` lists the words for completion.
