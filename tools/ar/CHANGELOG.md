# ar changelog

## Unreleased
* **Added: `ar completion bash|zsh`**: the script that completes the commands and flags of `ar` from `ar --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 16 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.0
- New tool (ar.jex: parse, build, main). Archive bytes equal `ar rcD` on 6 members (short, long, empty, odd size names).
