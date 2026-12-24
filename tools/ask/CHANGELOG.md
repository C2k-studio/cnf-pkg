# ask changelog

## Unreleased
* **Changed: the 5 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.3
* **Fixed: a long unknown flag was taken for a word of the question** (`ask --no-such-option-xyz` searched for it and exited 0; the check only looked at words shorter than 12 letters): a word that starts with `--` is a flag whatever its length, so it now stops with `ask: unknown flag "..."`, the word that was meant, the flags that exist, and exit code 2 (as the shorter ones always did). Test in `test.sh`.

## 0.1.2 (2026-12-15)
* **Added: `ask --words`** (design 46: the commands, their operands and the flags, one on a line).

## 0.1.1 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.1.0
* **Added:** `ask`: a BM25 search over the texts in your folders (`-n`, `-d`, `ASK_DIRS`), English and Thai (pairs of characters for text without spaces).
* **Fixed:** none.
