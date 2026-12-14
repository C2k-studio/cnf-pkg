# cmsh: the shell of Chemora OS (a skeleton, 0.0.1)

The command shell of Chemora OS (`cmsh` = command shell, the shell of the terminal `cmf`). It replaces `jsh` (the owner's decision of 2026-12-14: the shell is written again, all of it).

**State of 0.0.1:** only the skeleton. The language and the code are still those of [jsh](../jsh/README.md) (so every script of `jsh` runs); what is new:
* the name `cmsh` (`SHELL=cmsh`, the messages);
* a script begins with the line `#!cmsh` and ends in `.cm` (a script that ends in `.jsh` or begins with `#!jsh` still runs, for three releases);
* the drive `h:` is home (`f:` is the old name, kept for three releases); the names `h s r c t l p d n v` and the digits are reserved: `drive new` refuses them (design 44).

**Not done yet:** the new language (the syntax is to be decided with the owner), the page `cmsh help` in the form of `docs/CLI-STANDARD.md` 2.1 (the first page is `help/cmsh.txt`), the files `~/.cmshrc` / `.cmsh_history` (it still uses `~/.jshrc` and `~/.jsh_history`), the prompt with `h:`.

Build and test: `sh build.sh`, `sh test.sh` (`JCMP=path` chooses the compiler). Licence: Mozilla Public License 2.0, as jsh.
