# glibc-run changelog

## Unreleased
* **Added: `glibc-run completion bash|zsh`**: the script that completes the commands and flags of `glibc-run` from `glibc-run --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 2 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.0
- New tool (TASKS item 20, GLIBC-PROGRAMS): glibc-run.jex: find_program, default_dir, main. Starts a program through the loader of the package glibc of cnf with --library-path. The name is provisional (grun is the name in Termux).
