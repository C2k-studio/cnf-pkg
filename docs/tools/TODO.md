# Tools not yet migrated to the command standard (docs/CLI-STANDARD.md in the compiler repository)

Migrated (help pages `help`, `help COMMAND`, `COMMAND --help`; a wrong word marked with `^`, the word that was meant, exit 2; tests): authj, discli, drive, ex, cnflink, jgit, jsh, cgate, makej, redev, jex, tarj.

**Known gap of the migrated tools:** the lines of their help pages are up to about 150 columns; section 4 of the standard wants at most 38 columns in the app (the pages of the files, 78). Fix for all at once: one wrapping function (`cli` library, `Cli::wrap(text, width)`) used when a page is printed, width from the terminal (38 in the app); then the tests check that no printed line is longer than the width.

The others still have the old help and the old message for a wrong word. For each one the missing points are: (1) `NAME help` and `NAME help COMMAND` pages (a tool of one job needs `--help` and `--version` only), (2) a wrong command or flag marked with the word that was meant and the list of the valid ones (exit 2), (3) the tests of section 7 of the standard in its `test.sh`. Order of work: the tools with commands first (ask, asco, ascode, fcode, jex, jene, apkj, zipj, tarj, jbox applets), then the tools of one job.

- alarm
- apkj
- cal
- calc
- cam
- imgj
- jbox
- jexcmp
- jrawser
- jvp4
- mujic
- nano
- python
- qrcode
- root
- simu86
- simucli
- tar
- unzip
- wget
- yt-dlp

## Survey of 2026-12-12 night (each tool built and run: `--help`, then a wrong flag `--zzqqx`)

* 61 of 63 tools build and run here (`apkj`, `jvp4` do not: they need the Android tools / a library that this phone lacks).
* **All 61 have `--help` and exit 0.** 47 of them exit 2 for a wrong flag but with the old plain message: they lack the **marked message** (`^`, `did you mean`, the list of the valid words) and the tests of section 7. Those are the work that is left: airc airn alarm at bc cal column denoise dig drago du exai fd files hash image jash jene jpty jx86 less mipo mixsf multi nc netscan note rg split tar todo top vaken view watch xtorch xxd (and jbox: its applets).
* **By design a word that looks like a flag is the content** (no wrong-flag message): `qrcode` (the text of the code), `calc` (an expression), `mujic` (a song), `jrawser`, `cam` (needs the app), `imgj` (its own usage with exit 1 for a missing argument, to be 2). `unzip` and `wget` forward to `zipj` / `cgate` (their flags are the flags of those).
* The cheapest way for the 47: the library `cli` (`Cli::wrong`, `Cli::wrap`, released with the next push of Jcmp-libs) used in each tool, one commit per tool with its `test.sh` lines, as done for the 17 tools above.

* **Done in a batch (2026-12-12 night, a script that changes only the message at the place where the tool already refused a wrong option; each has `test_cli.sh`, run from its `test.sh`; all full tests pass):** at bc column denoise dig hash image jene jpty jx86 less mixsf nc netscan split top vaken view watch xxd.
* **Still to do:** airc airn multi (their wrong word is a command, not an option), alarm cal exai files jash jbox jrawser mipo note todo xtorch du fd rg drago image-commands, and the rest of the list above. The list of options of the batch was read from the `--help` of each tool: where a valid option is missing from that text it is missing from the list in the message only (the tool still accepts it).

* **Second batch (command words):** todo jash files note: a wrong command is marked and the commands are listed (note: the first word is a note name, so only the message of its own error changed); full tests pass.

* **Third batch (command words):** mipo xtorch airc airn multi: a wrong command is marked and the commands are listed; `test_cli.sh` in each; full tests pass. Left with their own message functions (`wrong(why)` in drago exai fd rg, letters in du): to be moved to the same form by hand.

* **Fourth batch (by hand, they had their own message function):** drago exai fd rg du: the wrong option or command is marked and the valid words are listed; `test_cli.sh` in each; full tests pass.
