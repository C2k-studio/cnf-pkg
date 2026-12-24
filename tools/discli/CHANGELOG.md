# Changelog

## Unreleased
* **Added: `discli completion bash|zsh`**: the script that completes the commands and flags of `discli` from `discli --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 9 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.3.0 (2026-12-15)
* **Added: `discli bots FILE`: several bots at once** (owner: "a function to run various bots"). One file, one bot a line (`CHANNEL_ID [--name NAME] [--prefix X] [--reply TEXT]`, `#` is a comment, a text in "quotes" is one word); one login serves all of them and every bot answers only in its own channel with its own prefix. The file is read and checked first: a mistake says its line and nothing runs (exit 2). `discli help bots`, `discli --words`.

## 0.2.1 (2026-12-15)
* **Added: `discli --words`** (design 46: the commands, their operands and the flags, one on a line). The library discord 0.2.4: discli builds with the current compiler again.

## 0.2.0 (2026-12-13)
* **Added: the account** (ex-pkg #3): `discli login` asks for the token of a bot without showing it, checks it with Discord (`GET /users/@me`), says who it is and keeps it in `~/.config/discli/config` (mode 600); `discli logout`; `discli status` (which bot, where the token is, never the whole token; exit 1 when not logged in). `DISCLI_TOKEN` still works and wins over the file. A command without a token says `discli: not logged in (discli login)` (exit 2).
* **Added: help like `gh`**: `discli help`, `discli help COMMAND`, `discli COMMAND --help`; a wrong command or option is marked and the word that was meant is named (exit 2).

## 0.1.0

### Added

- Bot token based `send`, `read`, and live `watch` commands.
- `bot` mode with ping, echo, help, and configurable prefix and reply text.
- Offline argument and help tests.
