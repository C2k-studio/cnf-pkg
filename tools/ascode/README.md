# ascode: a harness for a model

`ascode` lets a model work in a folder, with the tools of the person: it reads, lists, searches, writes, edits and runs commands, and it asks before it changes anything. The model is yours to choose: Claude, another provider, or a server on this machine.

## First time
Run `ascode`. It asks three things:
1. **Who answers** (a number or a name)
2. **The API key** of that provider: paste it (the `Paste` key of the keys bar), Enter; it shows as stars, `q` leaves
3. **The model:** a number from the list, a word to filter it, or its name (Claude starts with `claude-opus-5-5`)

| Provider | Where a key is made | |
|---|---|---|
| `claude` | console.anthropic.com | Anthropic |
| `openrouter` | openrouter.ai/keys | many models with one key |
| `openai` | platform.openai.com | |
| `gemini` | aistudio.google.com | |
| `groq` | console.groq.com | |
| `deepseek` | platform.deepseek.com | |
| `mistral` | console.mistral.ai | |
| `together` | api.together.xyz | |
| `local` | no key | a llama.cpp server on this machine (port 8080) |
| `ollama` | no key | Ollama on this machine (port 11434) |
| `custom` | your own | any address that speaks "chat completions" |

The APIs are paid by use (some have a free part: see the provider). The model must be able to use tools, or it can only talk.

## Claude Code
Not a part of ascode: to use Claude Code, run the program `claude` itself ([how, in exshell](../../docs/CLAUDE-CODE.md)). The provider `claude` here is
the API of Anthropic with your own key.

## A talk
```
ascode
```
Type what you want, one line, and Enter. The arrows move in the line, Up and Down bring back earlier ones, Ctrl-C clears and a second Ctrl-C leaves. The talk is remembered until you leave or change who answers.

| Command | What it does |
|---|---|
| `/setup` | choose who answers, key, model |
| `/provider NAME` | another provider (a new talk) |
| `/models word` | the models it offers |
| `/model NAME` | another model (a new talk) |
| `/key` | a new API key |
| `/url ADDRESS` | the address of `local`, `ollama`, `custom` |
| `/mode ask` / `read` / `auto` | how changes are allowed |
| `/max N` | the longest answer in tokens (0: usual) |
| `/note TEXT` | told to the model every time (`/note none`) |
| `/limit N` | when the talk is longer than N characters (default 60000) the oldest tool results are cut to a line; 0: never |
| `/init` | make a short `ASCODE.md` here (never over an existing one) |
| `/save NAME` | keep this talk under a name |
| `/continue` | go on with the last talk |
| `/resume NAME` | go on with a kept talk |
| `/talks` | the kept talks |
| `/undo` | take back the last change of `write` or `edit` (again and again; says which file) |
| `/config` | the settings (the key is never shown) |
| `/clear` | a new talk |
| `/reset`, `/reset all` | forget the settings (and the keys); also `ascode reset` |
| `/help`, `/exit` | |

These choices stay in `~/.config/ascode/config`; a key is in its own file there, readable by you only.

Type `/` and the list of commands shows under the line: letters narrow it, Up / Down choose, Tab completes (Enter on a part of a name also completes it; a whole name is sent).

## One task
```
ascode "what is in this folder?"
ascode "fix the error in main.jex"
ascode --mode read "explain main.jex"
ascode --model claude:claude-haiku-5-5 "a small question"
ascode --provider openrouter --model NAME "a question"
ascode config
```
The key is only sent to the API; it is never printed.

```
ascode --model mock:script.txt --mode auto "a task"
```
(a scripted model, for tests)

```
ascode --continue "and now the tests"
ascode --resume work
```
The talk is kept in `~/.local/share/ascode/last.talk` after each answer (`NAME.talk` for `/save NAME`; the key is never in it). `--continue` and `--resume` need the same kind of provider as the one that made the talk.

Modes: `ask` (the default: a change needs a y), `read` (changes are refused), `auto` (changes inside the folder are done; a path outside it is asked).
Tools of the model (as a script writes them): `read PATH [| FROM | TO]` (all of it, or the lines FROM to TO, counted from 1), `list [DIR]`, `search TEXT [DIR]`, `glob PATTERN` (file names below the folder; `*` and `?`, `**` crosses folders, a pattern without `/` is tried on the name alone; at most 200, `.git` skipped), `write PATH | TEXT`, `edit PATH | OLD | NEW` (OLD must be in the file once), `run COMMAND`. A tool that changes is refused in mode `read`.
License: MPL-2.0. Build: `JCMP=path sh build.sh`. Test: `sh test.sh`.

## Notes of the project
If the folder holds `ASCODE.md` (or `~/.config/ascode/ASCODE.md`), its text is told to the model at the start of every talk, after `/note`. `/init` writes a short template.

## A short lesson
1. Look around:
```
printf 'tool list .\ndone\n' > s.txt
ascode --model mock:s.txt --mode read look
```
2. Find files and read a few lines of one:
```
printf 'tool glob *.md\ntool read README.md | 1 | 5\ndone\n' > s.txt
ascode --model mock:s.txt --mode read look
```
3. In a talk: `/init`, fill in `ASCODE.md`, ask for a change, `/undo` if you do not like it.
4. `/save work`, leave with `/exit`, later `ascode --resume work`; `ascode --continue` takes the last one.
5. A long talk: `/limit 20000` keeps the request small by cutting old tool results.

## Install
```
cnf install ascode
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s ascode
```
