# neuron changelog

## Unreleased
* **Added: `xtorch completion bash|zsh`**: the script that completes the commands and flags of `xtorch` from `xtorch --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 84 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.6.7
* **Changed: the lines of `xtorch --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.6.6
* **Fixed: a program that waits for the app ends when the session dies** (the terminal is closed) instead of hanging (library exapi 0.1.5: a request to the app watches the terminal). `tools/_gh/check_ctrlc.py` checks Ctrl-C and a dead session on 16 commands: all end within 3 s and leave no process behind.

## 0.6.5
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.6.4
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.6.3 (2026-12-15)
* **Added: the animation of `xtorch train`** on a terminal: a spinner, the bar of the round, the loss and a sparkline of the loss of the last looks (libraries anim and viz); on a pipe the lines are as before.

## 0.6.2 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.6.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.6.0
* **Changed:** the tool was called `neuron`; it is `xtorch` now (the command, the library `<xtorch>`, the folder `~/.xtorch`). The first run moves an old `~/.neuron` folder to `~/.xtorch`; model files of the old format are still read.

## 0.5.0
* **Added:** `neuron gpt train FILE|FOLDER` trains a GPT with attention (the library `neuron`) byte by byte on a file or on every text file of a folder: sizes tiny / small / medium / large, `minutes=N` to stop by itself, the loss on a tenth of the text that is never learned (the check), samples while it learns, saving after each report, `resume=1`. `neuron gpt write MODEL "start"` and `neuron gpt info MODEL`. `neuron llama MODEL.gguf "start"` runs GGUF models of the Llama family (Q8_0 / Q4_0 kept as int8, SDOT products: about 120 tokens per second for a 15 M model) and `neuron bench MODEL.gguf` measures them. Step (d) of TRAINING-PLAN.md (a small attention model for free text) is this.
* **Fixed:** none.

## 0.4.1
* **Changed:** `xr` answers "I do not know that. Ask me about the tools of Jaric ..." when no question of the talk is like yours, instead of the noise that the small model writes (`xr what` printed letters in a mess). A model without a talk still writes freely; `jash set xr.free_text on` brings the writing back for a model with a talk.

## 0.4.0
* **Added:** the assistant looks for the answer before it asks the model. `neuron train` keeps the pairs `You: question` / `Bot: answer` of the text inside the `.jw` file (a line `pairs N` and then one line for each); `xr`, `xr start` and `neuron chat` find the question that is the most like the new one (how many groups of three letters they share, after small letters and without marks) and give its answer when the likeness is 0.5 or more; else the model writes on as before. So "how to stop a program?" gets the answer of "how do i stop a program". Settings in `~/.jash`: `[xr] search = on | off`, `match = 0.5`. Old models without pairs work as before.
* **Added:** `neuron eval MODEL.jw TEST.txt` measures how many of the test questions (never learned in that form) are answered right: by the search alone, by the model alone and by both as xr does it.
* **Measured** with the project xaiorin (1120 learned pairs; 672 test pairs asked in other words): search 96%, the model alone 19% (it must write the whole answer exactly), both 96%. A bigger model on this much text does not make the model alone good; the search is what answers.
* It is a search, not understanding: a question about something that is not in the text still gets a sentence of the model.

## 0.3.1
* **Added:** `neuron where` (and `xr where`): shows the folder of the assistant (`~/.neuron`, a hidden folder because its name starts with a dot) and each file with its size: the model, the events, the learned talk, the settings.

## 0.3.0
* **Added:** the assistant learns from the shell. `xr learn` (or `neuron learn`) reads `~/.neuron/events.txt` (written by jsh 0.8.0 when the setting "xr learns from the shell" is on), makes `~/.neuron/learned.txt` (a wrong command followed by the right one: "Did you mean: git status"; the commands that follow each other) and goes on training the assistant model for 3 rounds (`neuron train DATA -o OUT -i MODEL` does that for any model). `xr forget` deletes what was seen. Nothing is sent anywhere; the learning is a toy until there is much text.
* **Changed:** a new model always has the whole printable ASCII in its vocabulary (so it can learn commands later). Older models still load.

## 0.2.0
* **Added:** the assistant **xaiorin** (short `xr`, also `xaiorin`: the same program under that name, installed with the tool). `xr start` puts a small server on this machine (127.0.0.1) in the background: it keeps the model in memory and remembers the talk; `xr status`, `xr stop`, `xr reset`. `xr "question"` gives one answer, `xr` alone is a chat; both use the background program when it runs and load the model themselves when it does not. Settings in `~/.jash`, section `[xr]`: `port` (7790), `temperature` (0.7), `max` (200), `autostart` (read by the Jaric app: start with the app).
## 0.1.0
* **Added:** the tool `neuron`: train and run small AI models on the phone, all in J2K. `neuron train DATA.txt -o MODEL.jw` learns to continue a text (a small language model: a vector for each byte, the last `-k` bytes side by side, one layer of `-h` neurons, a draw of the next byte; saves after every round), `neuron run MODEL.jw "start"` writes on, `neuron chat [MODEL.jw]` talks with the model (lines `You: ...` / `Bot: ...`), `neuron install MODEL.jw` makes a model the assistant of this phone (`~/.neuron/assistant.jw`; `neuron chat` without a file uses it), `neuron info`, and `neuron ask` for the numeric models of the library `neuron`.
* The file `.jw` version 2 (`neuron-jw 2`, `kind charlm`): a text file with the sizes, the vocabulary and the numbers.
* The source (`neuron.jk`) is the trainer too: read it, change it, build it with `jcmp`.
