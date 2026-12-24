# install changelog

## Unreleased
* **Added: `install completion bash|zsh`**: the script that completes the commands and flags of `install` from `install --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 7 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.1
- install.jex copy_one: the file is made with Sys::open (create, O_EXCL after the old file is removed, mode 600) and gets its final mode after the bytes are written; before: Fs::write_bytes with the default mode, so a secret copied with -m 600 could be read by others for a moment and a link put in its place was followed.

## 0.1.0
- New tool (install.jex: copy_one, make_dirs, mode_of, main). Missing operand and a bad mode exit 1 like GNU; an unknown option exits 2 (CLI standard).
