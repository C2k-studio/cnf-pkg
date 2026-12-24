# Changelog of redev

## 0.1.5
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.4
* **Added: `redev completion bash|zsh`**: the script that completes the commands and flags of `redev` from `redev --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 10 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.3
* **Added: `redev --words`** (the words of the tool for the shell and the guess: `# redev 0.1.3`, then `cmd` / `arg` / `flag` lines; docs/CLI-STANDARD.md section 11): it was the one of the 10 tools of the catalog that did not have it. The version is 0.1.3.

## 0.1.2 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.1.1 (2026-12-09)
* **Fixed:** the tests opened the issue form in the browser of the developer (an issue "Register: mytool" was made by it). `REDEV_NO_OPEN=1` stops redev from opening a page or a mail program (the tests set it); the README says so.

## 0.1.0 (2026-12-09)
* **Added:** the form (asks name, e-mail, tool, repository, commit, what it does, what it touches, notes, the way to send), checks every answer, writes `redev-NAME.txt`; the ways `mail` (a `mailto:` link with the application), `git` (the issue form with the fields filled, no e-mail in the page) and `file`; `redev check FILE.jex` for the header `// ex-registration:`. Options skip the questions.
