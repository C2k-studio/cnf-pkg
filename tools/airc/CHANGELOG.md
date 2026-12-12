# airc changelog

## 0.2.2 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.2.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.2.0
* **Added:** `airc inspect URL` (the way, headers, title, links of a page) and `airc site URL` (a check of a site of yours; it was `mipo scan`), and the hand-overs `dns`, `tcp`, `ip`, `route`, `ssh`, `scp` (they were commands of `mipo`).

## 0.1.0
* **New tool** (replaces `netscan`): a small kit to test the safety of a network or a web server you own or have permission to test.
  * `airc scan` — which TCP ports answer (the old `netscan`, same options); on 127.0.0.1 it says when an open port belongs to "a program on this device" (as far as the system lets a program know; no name without root).
  * `airc vuln URL` — a short, plain check of a web server: plain http, missing HSTS/CSP/X-Frame-Options/X-Content-Type-Options, the `Server` header.
  * `airc sim HOST PORT` — a safe load test (many connections at once, with a report of accepted/refused/no-answer). It refuses any address that is not loopback or private, so it cannot be pointed at someone else's server.
* **Fixed:** the warning now also says "or have permission to test".
