# vaken changelog

## Unreleased
* **Added: `vaken completion bash|zsh`**: the script that completes the commands and flags of `vaken` from `vaken --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 57 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.2.9
* **Changed: the lines of `vaken --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.2.8
* **Fixed: a program that waits for the app ends when the session dies** (the terminal is closed) instead of hanging (library exapi 0.1.5: a request to the app watches the terminal). `tools/_gh/check_ctrlc.py` checks Ctrl-C and a dead session on 16 commands: all end within 3 s and leave no process behind.

## 0.2.7
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.2.6
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.2.5 (2026-12-15)
* **Added: glTF / GLB triangle strips (mode 5) and fans (mode 6)** (they were "the glTF has no triangles"). **Fixed: the help said OBJ, STL, PLY only; it says GLB and glTF too** (and that a Draco or meshopt file is told, not read). Tested with interleaved buffers, 32-bit indices, node hierarchy with rotation, strips and fans.

## 0.2.4 (2026-12-15)
* **Added: a spinner while a model is read** (library busy; a terminal only).

## 0.2.3 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.2.2 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.2.1
* **Changed:** the keyboard key by key (raw mode) is `Term::raw_on` / `raw_keys` / `raw_full` / `raw_off` of the library, not a copy of the termios code.
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.2.0
* **Added:** **GLB and glTF** (`.glb`, `.gltf` with a `.bin` file or the data inside): the meshes of the scene, moved, turned and scaled by the matrices of their nodes (a model of many parts keeps its shape); the **colour** of a material (`baseColorFactor`) is the colour of its triangles; `--info` prints the colour of the first triangle.
* **Not read yet:** textures (the picture on a surface), skins and animations, models packed with Draco or meshopt (the message says so).
* **Fixed:** the message for a file that is no model names the formats it reads.

## 0.1.0
* **Added:** the first version: OBJ, STL (text and binary) and PLY (text and binary) models in the screen window of exshell, turned with a finger, solid or wire.
