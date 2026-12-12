# Changelog

## 0.5.2 (2026-12-13)
* **Added: a wrong option** is marked with `^`, the word that was meant is named, the options are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.5.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.5.0
* **Added:** the options of a scanner: `-t MS` time to wait, `-v` closed ports too, `-o FILE`, `--json`, `--top N` (the commonest ports; the default is the top 100), `--threads N` (ports tried at the same time, 200), `--service` (names of about 60 services; on by default, `--no-service`), `--interface ADDRESS` (the local address to scan from). Ports are tried together without blocking, so 65535 ports take about a minute.
* **Changed:** with no `-p` the top 100 ports are scanned (it was 13).

## 0.4.0
* **Changed:** `--own` is gone: any address may be scanned. Every run prints a warning on the error output: not for use against the law, made for learning, the maker is not involved.

## 0.3.0
* **Changed:** no limit of one address or 1024 ports any more; names are looked up (the address found must still be private, or `--own` is given).

## 0.2.0
* **Added:** `--own`: scan an address outside your network when it is a server of yours (one address, at most 1024 ports, said on the error output).

## 0.1.0
* **Added:** the first release: a TCP connect scan limited to loopback and private addresses.
