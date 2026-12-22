# traceroute: the way to a host

```
traceroute HOST           each router on the way, with the time of 3 probes
traceroute -m 20 -q 2 -w 1 -p 33434 HOST     hops, probes, seconds, first port
```
A line with `*`: no answer (many routers do not answer). No root: UDP probes, the answers are read from the error queue of the socket. IPv4. Exit 0 reached, 1 not, 2 wrong words. License: MPL-2.0. Test: `sh test.sh`.

## Install
```
cnf install traceroute
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s traceroute     # with curl
```

## A short lesson
1. `traceroute --help` shows every word of the tool.
2. `traceroute --version` prints the version.
3. `traceroute --words` lists the words for completion.
