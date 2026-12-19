# Changelog

## 0.1.4
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.1.3
* **Changed: the tool uses the library `exapi` (`#import <exapi>`) instead of its own copy of exapi.j** (the copy clashed with the library once a library such as busy imports it).

## 0.1.2 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.1.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.1.0
* **Added:** the first release: `alarm TIME [message]` (10m, 1h30m, 90s, 07:30), `ls`, `cancel`; a notification and vibration in the app.
