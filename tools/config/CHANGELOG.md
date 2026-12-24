# Changelog

## Unreleased
* **Added: `config completion bash|zsh`**: the script that completes the commands and flags of `config` from `config --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 5 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.0
* The first version: show, get or set a setting of the build file (makej). Separate from jex and makej (owner, 2026-12-19).
