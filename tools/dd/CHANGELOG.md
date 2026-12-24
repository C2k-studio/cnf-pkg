# dd changelog

## Unreleased
* **Added: `dd completion bash|zsh`**: the script that completes the commands and flags of `dd` from `dd --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 8 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.0
- New tool (dd.jex: main, size_of, fmt_unit, report, write_all); the output of 11 operand sets, seek with/without notrunc and stdin/stdout equals GNU dd (test_dd.py).
