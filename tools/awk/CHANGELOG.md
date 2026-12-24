# awk changelog

## Unreleased
* **Added: `awk completion bash|zsh`**: the script that completes the commands and flags of `awk` from `awk --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 37 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.0
- New tool (awk.jex: lex, the parser (parse_expr .. parse_stmt, parse_program), ev, exec, call_builtin, do_format, exact_round). 105 programs give the same output and exit code as gawk 5.4.1 (test_awk.py). Not done: functions of your own, ENVIRON, RS longer than one character.
