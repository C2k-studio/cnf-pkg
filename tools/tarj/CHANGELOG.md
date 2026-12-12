# tarj changelog

## 0.1.3 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.1.2
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.1.1
* **Fixed:** `tarj --help` (and `-h`) prints the usage and exits 0 (it printed it and exited 2).

## 0.1.0
* tarj (c, x, t) and gzj: tar (ustar, long names, GNU and pax names read), .tar.gz / .tgz, gzip files. Uses the library deflate.
