# Changelog

## Unreleased
* **Added: `ascode completion bash|zsh`**: the script that completes the commands and flags of `ascode` from `ascode --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 11 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.7.9
* **Fixed: the first line of `ascode --words` had no version** (it said `# ascode`; the form of the other tools, docs/CLI-STANDARD.md section 11 and the test of each, is `# ascode VERSION`): now `# ascode 0.7.9`. Test in `test.sh`.

## 0.7.8
* **Fixed: a program that waits for the app ends when the session dies** (the terminal is closed) instead of hanging (library exapi 0.1.5: a request to the app watches the terminal). `tools/_gh/check_ctrlc.py` checks Ctrl-C and a dead session on 16 commands: all end within 3 s and leave no process behind.

## 0.7.7
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.7.6
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.7.5 (2026-12-15)
* **Added: a spinner "thinking" while the assistant answers** (library busy; a terminal only; nothing in a pipe).

## 0.7.4 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.7.3 (2026-12-13)
* **Added:** a wrong flag (`ascode --mdoe read`) is marked with `^`, the word that was meant is named, the flags are listed, exit 2 (it used to become a part of the task); `ascode help` shows the help.

## 0.7.2
* **Changed:** the keyboard key by key (raw mode) is `Term::raw_on` / `raw_keys` / `raw_full` / `raw_off` of the library, not a copy of the termios code.
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.7.1
* **Added:** `--help` ends with examples.
## 0.7.0
* **Removed:** the provider `claudecode`, `/login` and `ascode login`: run `claude` itself (it was the source of several faults; the owner's word).

## 0.6.3
* **Fixed:** moving the cursor in the typed line made the letters on its right disappear (also when Enter was pressed there).

## 0.6.2
* **Fixed:** the provider `claudecode` said "claude (Claude Code) is not here" when Claude Code was installed with npm (its script starts with `#!/usr/bin/env node`).

## 0.6.1
* **Fixed:** the first session (or any session whose answerer has no key) now asks **who answers?** first, with a list (claude is one choice among many, not the way); before, it went straight to a Claude key. Enter alone takes the set answerer only when it can work.

## 0.6.0
* **Added:** the provider `claudecode`: Claude Code (the command `claude`) answers with its own login (`ascode login`, `/login`); modes map to its permission modes, `/model` to its `--model`, the talk goes on with `--continue`.

## 0.5.1
* **Changed:** HTTP 429 (a shared free model that is full) and 502/503 say what to do (wait, or choose another model).

## 0.5.0
* **Added:** after `/models`, a number chooses that model (it was sent to the model as a message before).
* **Added:** type `/` at the prompt and the commands show under it; keep typing to narrow the list, Up / Down choose, Tab (or Enter on a part of a name) completes it.

## 0.4.0
* **Added:** the note of the project: `ASCODE.md` of the folder (or `~/.config/ascode/ASCODE.md`) is told to the model at the start of every talk; `/init` makes a template (never over an existing file).
* **Added:** a talk is kept after each answer (`~/.local/share/ascode/last.talk`); `ascode --continue`, `/continue`, `/save NAME`, `ascode --resume NAME`, `/resume NAME`, `/talks`.
* **Added:** long talks: over `/limit N` characters (default 60000) the oldest tool results are cut to a one-line note; the last 6 messages are never cut.
* **Added:** `/undo` takes back `write` and `edit` changes of this talk, one after the other.
* **Added:** the model tools `glob PATTERN` and `read PATH FROM TO` (line range; `read PATH` works as before).

## 0.3.1
* **Added:** the arrows, Home, End, Delete and Up / Down work at the prompt (also with Thai); `ascode reset` and `/reset` forget the settings (`--all`, `/reset all`: the keys too); a mistyped command is answered with the near one.
* **Fixed:** arrow keys printed `^[[H`; Ctrl-C left at once (now: once clears, twice leaves); an account low on credit got "HTTP 402" (now the answer is limited to what can be paid and asked again; OpenRouter is asked for at most 4096 tokens).

## 0.3.0
* **Added:** other providers: `openrouter`, `openai`, `gemini`, `groq`, `deepseek`, `mistral`, `together`, `local` (llama.cpp), `ollama` and `custom` (any address that speaks chat completions). `ascode setup` chooses who answers, the key and the model (listed from the provider).
* **Added:** settings that stay (`~/.config/ascode/config`): `/provider`, `/models`, `/model`, `/url`, `/mode`, `/max`, `/note`, `/config`; `ascode config`; `--provider`, `--url`.
* **Fixed:** a key is never sent over plain http (only https, or this machine itself).

## 0.2.1
* **Added:** the key shows as stars while it is pasted; `q` leaves the question.
* **Fixed:** one empty line ended the question (a pasted key could then go to the shell); marks and spaces round a pasted key were saved with it.

## 0.2.0
* **Added:** a session: `ascode` (or `ascode claude`) asks for the API key the first time (not shown, saved for you only), then you talk line by line; `/help /model /mode /key /clear /exit`.
* **Added:** the model Claude (`ascode "task"`, or `--model claude:ID`): the Messages API with the six tools, the key from `~/.config/ascode/key` (or `ANTHROPIC_API_KEY`), never printed; the default model is `claude-opus-5-5`.
* **Fixed:** `ascode claude` said "a model is needed".

## 0.1.0
* **Added:** `ascode`, a harness for a model (like the claude command), step A1: the loop, the tools `read`, `list`, `search`, `write`, `edit` (the old text must be in the file once), `run` (a command of jsh, the output comes back), the modes `ask` (the default), `read` and `auto`, and a scripted model for tests (`--model mock:FILE`). The models claude (API) and llama come next.
