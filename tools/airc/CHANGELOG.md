# airc changelog

## Unreleased
* **Added: `airc completion bash|zsh`**: the script that completes the commands and flags of `airc` from `airc --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 46 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.5.17
* **Changed: the lines of `airc --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.5.16
* **Fixed: `airc` did not build with the current compiler** (`airc.jex:542`, `cmd_vuln`: `error: a value that frees itself can only be taken from a call or from a local variable (it moves); use a pointer for the rest 'HttpResponse'`): the answer of `Web::request` has a `free(self)`, so `r = v;` (copying it out of the `switch`) is refused. `cmd_vuln` now reads the status and the five headers it needs (`Strict-Transport-Security`, `Content-Security-Policy`, `X-Frame-Options`, `X-Content-Type-Options`, `Server`) **inside** the `Result::Ok(v)` arm, where the answer is a pointer, into plain `String` variables; the checks and the text they print are the same. `sh tools/airc/test.sh` ("airc tests passed", "airc cli test: ok") passes with `jcmp` of 2026-12-22. Found by building every tool of the catalog from source (EC-1).

## 0.5.15
* **Fixed: a program that waits for the app ends when the session dies** (the terminal is closed) instead of hanging (library exapi 0.1.5: a request to the app watches the terminal). `tools/_gh/check_ctrlc.py` checks Ctrl-C and a dead session on 16 commands: all end within 3 s and leave no process behind.

## 0.5.14
* **Changed: the radar is not hazy and white in the app cmf any more**: while the picture is drawn over itself the program asks the app for no glow on new letters (`OSC 7777;glow;off`, library anim 0.9.0); it gives it back when the picture is gone.

## 0.5.13
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.5.12
* **Added: `airc dnssec DOMAIN`** (is the zone signed: DNSKEY there, and does the parent hold its DS? the signatures are not verified), **`airc ipv6 HOST`** (the AAAA records next to the A records; reachability is not tried, the sockets are IPv4) and **`airc ping HOST...`** (the same as `airc scan ping`).

## 0.5.11
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.5.10
* **Fixed: the radar page is never wider than the screen** (library anim 0.8.2): zoomed in a long way (10 to 14 columns) the radar of 23 columns wrapped and the page was eaten ("ugr"); it narrows to the screen now.

## 0.5.9
* **Fixed: the status line of the scan picture is no longer cut at half of the screen** (library anim 0.8.1): `cnf upgrade` showed "urg", the hint of the WiFi radar "turn slow". More of it shows, the bar only takes what is left.

## 0.5.8
* **Fixed: the note under the result of `airc scan` (who owns a port) is cut into lines at the spaces by the width of the screen** (it was cut in the middle of a word: "n / ever").

## 0.5.7
* **Added: the dots of `airc scan wifi` go where the signal is** (owner: "as real as possible"): the app gives the direction of the phone (`heading`, its compass); for every network the radar keeps the direction in which the phone pointed when the signal was strongest, so turn slowly and the dot moves to the way of the router. It is a rough way (a WiFi scan tells only the strength; a body in front of the antenna weakens the signal). Without a compass the dots stay where they were.
* **Changed: the warning of `scan` is cut into lines at the spaces by the width of the screen** (the screen of the app cut a long line in the middle of a word). The radar tick follows the speed setting (library anim 0.8.0: `ANIM_SPEED`).

## 0.5.6
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.5.5
* **Added: `airc scan ping -c COUNT -i SECONDS -t MS HOST...`**: repeat the check with the time of each try and a summary (tried, answered, loss, min/avg/max).

## 0.5.4
* **Changed: `airc --help` is in groups (around you, a host, a web server), one line for each command, flags and examples apart** (it was one dense page). Same words as before.

## 0.5.3
* **Added: in `airc scan bluetooth` the arrows choose a device (mark >), `p` pairs with it and `u` unpairs it** (the app cmf asks Android; new commands `btpair` and `btunpair` of the app). The arrows also choose in `airc scan wifi`.

## 0.5.2 (unreleased)
* **Fixed: `airc scan bluetooth` no longer freezes** (the scan of the app takes 4 s; a helper process asks for it and the radar and the keys go on; sounds are asked by their own process). A quiet `radar_tick` sounds once a turn of the sweep.
* **Removed: `airc sim`** (the load test). airc is a tool of what is around you and of plain checks: scan (ports, wifi, bluetooth, lan, ping), vuln, inspect, site, dns, tcp, ip, route, ssh, scp. `scan` was never limited to a private address (only `sim` was), so it still reaches any host.

## 0.5.1
* Added: `airc scan ping HOST...` (is the host there? several hosts; up and ms, or no answer).


## 0.5.0 (2026-12-15)
* **Added: in `airc scan wifi` the names of the networks are listed under the radar and on the radar (the numbers 1 to 9), and `j` opens a box to move through the names and choose one: Enter joins** (a secured network asks for its password in the terminal; the app asks Android, which shows its own question). **Every check has the radar page while it waits**: `airc vuln`, `airc inspect`, `airc site`, `airc sim` (a terminal only). Libraries busy 0.3.0, menu 0.1.1, anim 0.7.2; the command `wifijoin` of the app cmf.

## 0.4.1 (2026-12-15)
* **Added: `airc scan bluetooth`** (or `bt`): the radar of the Bluetooth devices around and the paired ones, until q (green new, red a device without a name, yellow weak, white the others); the app cmf scans (its command `bluetooth`, the permission is asked the first time).

## 0.4.0 (2026-12-15)
* **Added: `airc scan wifi`** (owner): a radar that looks for the WiFi networks and hotspots around until `q`, Esc or Ctrl-C: a dot for each network (the nearer to the middle the stronger; **green** new, **red** open (no password), **yellow** weak, white the others), the six strongest listed under the radar, a sound when a new one is found; at the end the list of all of them (name, dBm, channel, security, address). The app cmf scans (its new command `wifi`: it asks for the location the first time: Android needs it for the list of networks); on Linux `nmcli` is used. **`airc scan lan`**: the same radar for the devices of this network (every host of the /24 is tried on four ports; an answer or a refusal means that it is there; this machine is yellow). In a pipe: one plain list. Test `test_live.py` (a pretend app).

## 0.3.3 (2026-12-15)
* **Added: `airc --words`** (design 46: the commands, their operands and the flags, one on a line: `cmd`, `arg`, `flag`), so that the shell and the guess know the words of the tool.

## 0.3.2 (2026-12-15)
* **Changed: the radar of `airc scan` is in colour** (library anim 0.2.0): green dots for the open ports that flash bright when the sweep passes, a green trail, dim rings.

## 0.3.1 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.3.0 (2026-12-15)
* **Added: a live radar for `airc scan`**: on a terminal a radar sweeps while the ports are tried, an open port is a blip, with the count and a bar below; it is drawn on the error output over the last picture and the result stays alone at the end. Not on a terminal, not with `--json`, not with NO_COLOR. Uses the library `anim`.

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
