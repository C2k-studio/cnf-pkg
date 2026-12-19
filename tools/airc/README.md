# airc

A small kit to test the safety of a network or a web server **you own, or have written permission to test**. Replaces `netscan` (it still works for a
while, but says to use `airc scan` instead).

```
airc scan HOST                  which TCP ports answer (the old netscan)
airc scan HOST -p 22,80,8000-8100
airc scan 192.168.1.5 --top 20 -v -t 500
airc vuln URL                   a short, plain check of a web server: plain http, missing security headers, the Server header
airc tcp HOST PORT | -l PORT | -z HOST 20-30   talk over a TCP connection (instead of nc)
airc dns NAME [TYPE] [@SERVER]   look a name up (instead of dig)
airc ip / airc route             the addresses and the routes of this machine (instead of ip, ifconfig, route)
airc dnssec DOMAIN | airc ipv6 HOST   is the zone signed / has the name an IPv6 address
airc ping HOST... [-c N -i SEC]   is each host there? (the same as airc scan ping)
airc scan ping HOST...          is each host there? (up and ms, or no answer)
airc inspect URL                 the way (redirects), the headers, the title, the links, forms and scripts of a page
airc site URL [--strict]         a check of a site of yours: security headers, cookies, CORS, mixed content, broken links, robots.txt (it was mipo scan)
airc dns NAME | tcp HOST PORT | ip | route | ssh ... | scp ...   the tools dig, nc, ifconfig, route, ssh, scp, with the same care
```

## What each part does, and why

### `airc scan HOST` — which ports answer
Opens **one** connection to each port you ask about, reads whether it was accepted or refused, and closes it at once. That is the whole
operation: it is the same as a person typing an address into a browser and seeing whether a page comes back, just checked across many ports.
Because the cost to the other side is one quick connection per port, this is safe to run against any address, including a public one, and the
code has no restriction on the target. Same options as the old `netscan` (`-p`, `--top N`, `-t MS`, `--threads N`, `-v`, `-o FILE`, `--json`,
`--service`/`--no-service`, `--interface`). On `127.0.0.1` (your own device) an open port also says when it is "a program on this device" — the
system does not let a program read *which* program without root, so that is as far as it goes; there is no such hint for another machine.

### `airc vuln URL` — plain checks of a web server
Fetches **one** page — exactly what a browser does when you open a link — and looks for a short list of plain things in the reply: served
over plain `http` instead of `https`, no `Strict-Transport-Security`, no `Content-Security-Policy`, no `X-Frame-Options`, no
`X-Content-Type-Options`, and whether the `Server` header gives away the software underneath. One request, no login attempts, no guessing of
anything. This is not a full security audit, only a first, cheap look, and like `scan` it is safe to point at a public address: it is the same
load one visit to the page puts on the server.

**Made for learning and for testing what you own or have permission to test.** Every run of `scan` prints a warning. Whatever you do
with this is yours alone; the maker is not involved. Nothing here cracks a password, floods a network from outside, or hides who is doing it.

```
sh build.sh      # JCMP=path chooses the compiler
sh test.sh       # needs python3
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).

## Install
```
cnf install airc
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s airc     # with curl
```

## A short lesson
1. `airc scan 127.0.0.1` shows which ports are open on your own phone.
2. `airc vuln https://example.org` shows a short list of missing security headers.
3. `airc scan ping 127.0.0.1 8.8.8.8` shows which hosts answer.
