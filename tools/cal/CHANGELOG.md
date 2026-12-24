# cal changelog

## Unreleased
* **Added: `cal completion bash|zsh`**: the script that completes the commands and flags of `cal` from `cal --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 4 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.1
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.1.0
* **Added:** the first release: a calendar for the terminal (this month, a whole year, or one month).
* **Fixed:** none.
