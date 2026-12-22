# speed: how fast is the link

```
speed serve               on one device (port 5201; -p PORT; -1: one test, then end)
speed test HOST[:PORT]    on the other: send for 5 s, print Mbit/s   (-r: download, -t SEC: 1 to 60)
```
TCP only; it measures the link between the two, not the internet (for that use a server of the internet that runs `speed serve`). License: MPL-2.0. Test: `sh test.sh`.

## Install
```
cnf install speed
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s speed     # with curl
```

## A short lesson
1. `speed --help` shows every word of the tool.
2. `speed --version` prints the version.
3. `speed --words` lists the words for completion.
