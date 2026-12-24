# Changelog

## 0.1.9
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.8
* **Added: `jpty completion bash|zsh`**: the script that completes the commands and flags of `jpty` from `jpty --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 6 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.7
* **Added: `jpty --words`** (the words of the tool for the shell and the guess: `# jpty 0.1.7`, then `cmd` / `arg` / `flag` lines; docs/CLI-STANDARD.md section 11): it was the one of the 10 tools of the catalog that did not have it. The version is 0.1.7.

## 0.1.6
* **Added: Ctrl-C pressed again and again ends a program that does not stop** (owner, 2026-12-19: "I press it again and again and nothing happens"): the first press is the terminal's own (SIGINT to the group in front); the 3rd press within 3 seconds sends SIGINT to that group again, the 5th SIGTERM, the 7th SIGKILL, each with a line that says so. The shell's own group is never killed (the session stays). Test: test_ctrlc.py.

## 0.1.5 (2026-12-13)
* **Added: a wrong option** is marked with `^`, the word that was meant is named, the options are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.1.4
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.1.3
* fixed: a lone Esc was held until the next key arrived (it looked like the start of a size message); after 40 ms it goes to the program as a key

## 0.1.2
* fixed: a size change (zoom) arriving while typing could leak into the program as keys and make nano close; the size message is now kept across reads and the two directions use separate buffers

## 0.1.1
* --help and -V work (the standard of the tools: docs/STANDARD.md)

## 0.1.0
* First release.
