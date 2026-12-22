# Changelog of redev

## 0.1.3
* **Added: `redev --words`** (the words of the tool for the shell and the guess: `# redev 0.1.3`, then `cmd` / `arg` / `flag` lines; docs/CLI-STANDARD.md section 11): it was the one of the 10 tools of the catalog that did not have it. The version is 0.1.3.

## 0.1.2 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.1.1 (2026-12-09)
* **Fixed:** the tests opened the issue form in the browser of the developer (an issue "Register: mytool" was made by it). `REDEV_NO_OPEN=1` stops redev from opening a page or a mail program (the tests set it); the README says so.

## 0.1.0 (2026-12-09)
* **Added:** the form (asks name, e-mail, tool, repository, commit, what it does, what it touches, notes, the way to send), checks every answer, writes `redev-NAME.txt`; the ways `mail` (a `mailto:` link with the application), `git` (the issue form with the fields filled, no e-mail in the page) and `file`; `redev check FILE.jex` for the header `// ex-registration:`. Options skip the questions.
