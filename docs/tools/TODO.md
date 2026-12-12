# Tools not yet migrated to the command standard (docs/CLI-STANDARD.md in the compiler repository)

Migrated (help pages `help`, `help COMMAND`, `COMMAND --help`; a wrong word marked with `^`, the word that was meant, exit 2; tests): authj, discli, drive, ex, exlink, jgit, jsh, jurl, makej, redev, jex, tarj.

**Known gap of the migrated tools:** the lines of their help pages are up to about 150 columns; section 4 of the standard wants at most 38 columns in the app (the pages of the files, 78). Fix for all at once: one wrapping function (`cli` library, `Cli::wrap(text, width)`) used when a page is printed, width from the terminal (38 in the app); then the tests check that no printed line is longer than the width.

The others still have the old help and the old message for a wrong word. For each one the missing points are: (1) `NAME help` and `NAME help COMMAND` pages (a tool of one job needs `--help` and `--version` only), (2) a wrong command or flag marked with the word that was meant and the list of the valid ones (exit 2), (3) the tests of section 7 of the standard in its `test.sh`. Order of work: the tools with commands first (ask, asco, ascode, fcode, jex, jene, apkj, zipj, tarj, jbox applets), then the tools of one job.

- airc
- airn
- alarm
- apkj
- ascode
- ask
- at
- bc
- cal
- calc
- cam
- column
- denoise
- dig
- drago
- du
- exai
- fcode
- fd
- files
- hash
- image
- imgj
- jash
- jbox
- jene
- jexcmp
- jpty
- jrawser
- jvp4
- jx86
- less
- mipo
- mixsf
- mujic
- multi
- nano
- nc
- netscan
- note
- python
- qrcode
- rg
- root
- simu86
- simucli
- split
- tar
- todo
- top
- unzip
- vaken
- view
- watch
- wget
- xtorch
- xxd
- yt-dlp
- zipj
