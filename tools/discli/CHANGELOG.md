# Changelog

## Unreleased (0.2.0)
* **Added: the account** (ex-pkg #3): `discli login` asks for the token of a bot without showing it, checks it with Discord (`GET /users/@me`), says who it is and keeps it in `~/.config/discli/config` (mode 600); `discli logout`; `discli status` (which bot, where the token is, never the whole token; exit 1 when not logged in). `DISCLI_TOKEN` still works and wins over the file. A command without a token says `discli: not logged in (discli login)` (exit 2).
* **Added: help like `gh`**: `discli help`, `discli help COMMAND`, `discli COMMAND --help`; a wrong command or option is marked and the word that was meant is named (exit 2).

## 0.1.0

### Added

- Bot token based `send`, `read`, and live `watch` commands.
- `bot` mode with ping, echo, help, and configurable prefix and reply text.
- Offline argument and help tests.
