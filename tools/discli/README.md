# discli: Discord bot commands

`discli` sends and reads channel messages through a Discord bot account. It can watch a channel live or run a small reply bot. It uses the local Jex `discord`, `web`, and `websocket` libraries. Set `DISCLI_TOKEN` in your shell; never put a token in a command or file you share.

```
discli send ID TEXT             send one message
discli read ID [-n N]           read recent messages (1..100)
discli watch ID                 print new messages until Ctrl-C
discli bot ID [--prefix X] [--reply X]
                                run a reply bot until Ctrl-C
discli --help                   show usage
discli --version                show version
```

Bot mode answers `!ping` with `pong`, `!echo TEXT` with `TEXT`, and `!help` with its command list. `--prefix X` replaces `!`. If `--reply X` is given, `!reply` returns X. It ignores bot messages and messages outside the named channel.

This first version uses a bot token only. It does not automate a personal Discord account, manage servers or roles, register slash commands, or reconnect a dropped Gateway connection. The bot must already be invited to the server and have channel permission. Reading message text and prefix commands require Message Content Intent when Discord requires it.

## Install

```
cnf install discli
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s discli
```

The install commands apply after this tool is merged and released.

## A short lesson

1. Create a bot in the Discord developer portal, invite it to your server, and give it access to one test channel.
2. Set `DISCLI_TOKEN` in your shell without putting it in a shared file.
3. Run `discli read 123456789012345678 -n 5` to read the last five messages.
4. Run `discli send 123456789012345678 Hello` to send one message.
5. Run `discli bot 123456789012345678 --prefix ! --reply "Hello"`, then write `!ping` or `!reply` in that channel. Press Ctrl-C to stop.

## Build and test

```
sh build.sh
sh test.sh
```

License: MPL-2.0 (`LICENSE`).


## Several bots at once: `discli bots FILE`
```
# bots.txt: one bot a line: CHANNEL_ID [--name NAME] [--prefix X] [--reply TEXT]
123456789 --name news --prefix !
987654321 --name quiz --prefix ? --reply "the answer is 42"
```
`discli bots bots.txt` listens to all the channels with one login; each bot answers `ping`, `echo TEXT`, `help` (and `reply` with its own text) in its own channel with its own prefix. A mistake in the file says its line and nothing starts.
