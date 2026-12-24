# wget changelog

## 0.1.6
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.5
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.4
* **Added: `wget completion bash|zsh`**: the script that completes the commands and flags of `wget` from `wget --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).

## 0.1.3
* **Changed: the lines of `wget --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.2
* **Added: `wget --words`** (the words of the tool for the shell and the guess: `# wget 0.1.2`, then `cmd` / `arg` / `flag` lines; docs/CLI-STANDARD.md section 11): it was the one of the 10 tools of the catalog that did not have it. The version is 0.1.2.

## 0.1.1
* **Changed: wget forwards to `cgate`** (it forwarded to jurl, which was renamed cgate).

## 0.1.0
* **Added:** the first release: the common wget words, forwarded to jurl.
* **Fixed:** none.
