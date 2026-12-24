# tar changelog

## 0.1.5
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.4
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.3
* **Added: `tar completion bash|zsh`**: the script that completes the commands and flags of `tar` from `tar --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 3 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.2
* **Changed: the lines of `tar --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.1
* **Added: `tar --words`** (the words of the tool for the shell and the guess: `# tar 0.1.1`, then `cmd` / `arg` / `flag` lines; docs/CLI-STANDARD.md section 11): it was the one of the 10 tools of the catalog that did not have it. The version is 0.1.1.

## 0.1.0
* **Added:** the first release: the common tar words, forwarded to tarj.
* **Fixed:** none.
