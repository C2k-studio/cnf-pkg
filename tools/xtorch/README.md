# xtorch: small AI models on the phone, in Jex

Train a small language model on a text file, write with it, talk with it, and make it the assistant of your phone. Everything is Jex (the library `xtorch` and this program); no Python, no GPU needed. A model is one text file, `.jw`.

```
xtorch train DATA.txt -o MODEL.jw [-k 8] [-d 12] [-h 96] [-e 5] [-r 0.05]    learn a text (it saves after every round)
xtorch run MODEL.jw "start of a text" [-n 200] [-t 0.8]                      write on from the start (-t 0: always the most likely byte)
xtorch chat [MODEL.jw]                                                       talk: you type a line, the model answers; an empty line leaves
xtorch install MODEL.jw                                                      make it the assistant (~/.xtorch/assistant.jw): then  xtorch chat
xtorch info MODEL.jw                                                         what is in the file
xtorch gpt train FOLDER|FILE [size=small] [minutes=0] [steps=2000]          a GPT with attention (new, 0.5.0): see "The GPT" below
xtorch gpt write MODEL.gpt "start" [n=200] [temp=0.8]   xtorch gpt info MODEL.gpt
xtorch llama MODEL.gguf "start" [n=100]    xtorch bench MODEL.gguf              run GGUF models of the Llama family
xtorch ask MODEL.jw X1 X2 ...                                                a numeric model made with the library xtorch
```
How it learns: for every place of the text the model sees the last `-k` bytes and must guess the next one; a wrong guess changes the numbers a little (rate `-r`); one pass over the text is a round (`-e` rounds). A text of 3 KB takes about 10 seconds for 6 rounds; 1 MB takes hours: start small. `-k` is how far back it looks, `-d` the numbers for each byte, `-h` the neurons (more = remembers more, slower).

**The search before the model:** the pairs of the text are kept in the `.jw` file; when you ask, `xr` first looks for the question of the talk that is the most like yours (words in another order, small letters, a mark more or less) and answers with its answer; only when nothing is like enough (below `match`, 0.5) the model writes. Switch it off: `jash set xr.search off`.

**To teach it to chat**, write the text as lines of a talk, many of them, in the same shape: `You: hello`, `Bot: Hi!` (see `example/chat.txt`). `xtorch chat` puts `You: your line` and `Bot: ` in front of the model and stops the answer at the line end. It copies and mixes what it saw: a small model on a small text is a toy, a good one needs a lot of good text and many rounds.

The program `xtorch.jex` is the trainer: it is short, and it is yours to change (another model shape, another way to learn). Build: `JCMP=path sh build.sh` (jexcmp 1.2.0.0; the library xtorch is in `build/libs` of Jcmp or `jex install xtorch`).

## xaiorin (xr): the assistant that runs in the background
`xtorch install MODEL.jw` makes a model the assistant. It is called **xaiorin**, short **xr** (both names come with the tool: they are the same program):
```
xr start | stop | status | reset      the background program: keeps the model in memory and remembers the talk
xr "what is your name"                one answer;   xr  alone = a chat
```
Settings (`jash set xr.port 7791`; `free_text` off: when no question of the talk is like yours, `xr` says "I do not know" instead of letting the small model write noise; `on` brings the writing back): `port` (7790), `temperature` (0.7), `max` (bytes of an answer, 200), `autostart` (on / off: the Jaric app starts `xr start` when it opens; `jaric setting`, section "assistant").

## The tool and the library are two things
`cnf install xtorch` installs this **program** (train, run, chat, xr). `jex install xtorch` installs the **library** `<xtorch>` (a Jex source file with `Tensor` and `Network`, for your own programs). The project of `makej init -ai` needs only the program, and its steps install it by themselves.

## Install
```
cnf install xtorch
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s xtorch     # with curl
```
In jsh: `cnf install xtorch`.

## A short lesson
1. Get the sample: write a file `chat.txt` of lines `You: ...` and `Bot: ...` (40 or more lines, the same questions again and again help a small model), or copy `example/chat.txt`.
2. Train: `xtorch train chat.txt -o chat.jw -k 12 -d 8 -h 64 -e 6 -r 0.08`. Watch the loss go down.
3. Write: `xtorch run chat.jw "You: hello" -n 40 -t 0`.
4. Talk: `xtorch chat chat.jw`.
5. Keep it: `xtorch install chat.jw`; from now `xtorch chat` opens it. `makej init -ai` makes a project that does these steps (`makej train`, `makej ask`, `makej install`).

License: MPL-2.0. Test: `sh test.sh`.


## The GPT (xtorch 0.5.0): a model with attention that you train on any text
`xtorch gpt train` trains a GPT, the kind of model behind chat assistants, only small, on a file or on a whole folder (every `.md .txt .j .jex .sh .json .c .py ...` inside). It works byte by byte, so Thai, English and code need no tokenizer.
```
xtorch gpt train notes.txt                       # one file
xtorch gpt train docs/ size=medium minutes=10    # a folder, a bigger model, stops by itself after 10 minutes
xtorch gpt write model.gpt "the cat" n=200       # write with it (temp=0 always the most likely letter, 1.0 surprises)
```
Every 100 steps it prints the loss on the text it learns from, the **check** loss on the last tenth of the text that it never learns from (the number to trust: when it stops falling while the first keeps falling, the model is only remembering), the time per step and a sample. It saves each time (`out=model.gpt` and `model.gpt.cfg`); `resume=1` goes on from there.

| size | context | width | layers | numbers | step (batch 8) on a Kirin 990 |
|---|---|---|---|---|---|
| tiny | 32 | 32 | 1 | 0.03 M | ~30 ms |
| small (default) | 64 | 64 | 2 | 0.14 M | ~290 ms |
| medium | 128 | 128 | 4 | 1.0 M | seconds |
| large | 256 | 192 | 6 | 3.2 M | tens of seconds |

Other options: `batch=8` `lr=0.003` `ctx= d= heads= layers=` (the width of a head, d / heads, must be a multiple of 4) `every=100` `prompt=text`. An honest word: a model trained on a phone has thousands to some millions of numbers and reads megabytes of text; it learns the style and the habits of the text it reads and can complete a line, it does not know the world like the big models. For the assistant of the phone (xr) the search stays in front of any model.

`xtorch llama MODEL.gguf "start"` runs small GGUF models of the Llama family (e.g. `stories15M-q4_0.gguf` from Hugging Face `ggml-org/tiny-llamas`) with the weights kept as int8 and the SDOT instruction.
