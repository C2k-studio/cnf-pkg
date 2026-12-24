# Changelog

## Unreleased
* **Added: `sci completion bash|zsh`**: the script that completes the commands and flags of `sci` from `sci --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 22 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.1
* **Changed: the lines of `sci --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.0
* The first version (name OK by the owner 2026-12-19; designed by the AI, adjustable): **calc** with units (+ - * / ^ ( ), sqrt abs round floor ceil sin cos tan asin acos atan ln log log2 exp cbrt, pi, e; the answer is in the unit of the first quantity or `--in UNIT`; `5 m + 3 s` is refused), **convert** (length mass time area volume speed force energy power pressure frequency data angle, temperature C F K; compound units like km/h and m^2), **const** (20 constants with value, unit and a word), **units**, **base** (2 to 36), **stats**. `sci formula` (a library of formulas) is not made: the owner did not ask for it yet.
