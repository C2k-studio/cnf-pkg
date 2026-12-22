# curl: transfer a URL (the common curl words, forwards to cgate)

```
curl URL                  the answer on standard out
curl -o FILE URL          save as FILE            curl -O URL   save as the name in the URL
curl -s -S -L -f URL      quiet, show errors, follow redirects, fail on 4xx 5xx (cgate does the last three by itself)
curl -I URL               the head only           curl -i URL   head and body
curl -X POST -H 'A: b' -d DATA URL      a request (-d @FILE: from a file)
curl -u USER:PASS -A AGENT -w '%{http_code}' URL
```
`-k` is refused (exit 2): cgate always checks the certificate. An option that is not here exits 2. The work is done by `cgate` (`cnf install cgate`). License: MPL-2.0. Test: `sh test.sh`.

## Install
```
cnf install curl
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s curl     # with curl
```

## A short lesson
1. `curl --help` shows every word of the tool.
2. `curl --version` prints the version.
3. `curl --words` lists the words for completion.
