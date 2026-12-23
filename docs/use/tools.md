# The tools, A to Z

For: anyone who looks for a tool. Assumes nothing. Each row links the page of the tool; `cnf install NAME` installs it.

| tool | what it does |
|---|---|
| [afengine](../../tools/afengine/README.md) | films and songs: `afengine play FILE` in cmf; `afengine info FILE` reads mp4 / mov (own decoders come step by step) |
| [afsicli](../../tools/afsicli/README.md) | scan your music folder, list and search it, and play from a menu (popup or on the terminal) (MPL-2.0) |
| [airc](../../tools/airc/README.md) | check a network or web server you own or may test: `scan` ports, `vuln`, `inspect`, `site`, `dns` `tcp` `ip` `ssh` (MPL-2.0) |
| [airn](../../tools/airn/README.md) | the work of the web: `airn get`, `post`, `serve` a folder, `log`, `download` (MPL-2.0) |
| [alarm](../../tools/alarm/README.md) | a timer and an alarm clock that goes on in the background |
| [apkj](../../tools/apkj/README.md) | makes an Android apk from a Jex app without the Android tools |
| [ar](../../tools/ar/README.md) | make and read .a archives (GNU ar format: r q t x d p, c v) (MPL-2.0) |
| [ascode](../../tools/ascode/README.md) | a harness for a model (like the claude command): tools, modes ask / read / auto (MPL-2.0) |
| [ask](../../tools/ask/README.md) | finds the answer in your own documents (no model, no network) |
| [at](../../tools/at/README.md) | run a command later: in 10 minutes or at a time (MPL-2.0) |
| [authcli](../../tools/authcli/README.md) | your keys, tokens and two-step codes in one locked vault, like gh auth |
| [authj](../../tools/authj/README.md) | `authj` makes the codes of two-step logins (TOTP, like Google Authenticator) for GitHub and other sites; the secrets in a vault that a passphrase can lock (MPL-2.0) |
| [awk](../../tools/awk/README.md) | the awk language, a POSIX subset (patterns, fields, arrays, printf, sub, gsub, split, match); the output is compared with gawk (MPL-2.0) |
| [bc](../../tools/bc/README.md) | a calculator language for the command line |
| [beam](../../tools/beam/README.md) | send a file to a device on the same network (MPL-2.0) |
| [cal](../../tools/cal/README.md) | a calendar for the terminal (MPL-2.0) |
| [calc](../../tools/calc/README.md) | a calculator: sums, hex / binary / octal, `xor and or`, shifts, functions, variables (`calc "0xff xor 0x0f"`) |
| [cam](../../tools/cam/README.md) | `cam photo` and `cam scan`: the camera of the phone in the terminal of the Jaric app (photos, QR codes) (MPL-2.0) |
| [cgate](../../tools/cgate/README.md) | download from the web (like curl): `cgate LINK` saves the file and says its name; `-o -O -X -H -d -I -L`, https (MPL-2.0) |
| [cmsh](../../tools/cmsh/README.md) | the new name of jsh (the shell of Chemora OS): scripts `#!cmsh` and `.cm`, the drive `h:`, the cover CMF. [jsh](../../tools/jsh/README.md) is kept for three releases. The old text: line editing, ghost text, pipes, redirects, scripts (first line `[#jsh]`, `$1 $#`), aliases, `start PROGRAM` (a new tab), `jaric setting` in sections, `jaric -restart`, `jaric video` (MPL-2.0) |
| [cmsize](../../tools/cmsize/README.md) | Compress and make archives: cmsize pack |
| [cnf](../../tools/cnf/README.md) | The package tool and the commands of the system: cnf install, upgrade, checkup, search, history, verify, run, the settings of the app (was ex) |
| [cnflink](../../tools/cnflink/README.md) | `cnflink -viw -snd -sh -cll -ap -aps -ntf`: links the terminal to the apps and notifications of the phone (was jearlink; MPL-2.0) |
| [column](../../tools/column/README.md) | lines text up in columns |
| [compass](../../tools/compass/README.md) | The compass of the phone on a radar: the letters N E S W turn as the phone turns, with the way in words and degrees |
| [config](../../tools/config/README.md) | show, get or set a setting of the build file (makej) |
| [curl](../../tools/curl/README.md) | transfer a URL, the common words (forwards to cgate) (MPL-2.0) |
| [data](../../tools/data/README.md) | tables and numbers in csv, tsv and json files or a pipe |
| [dd](../../tools/dd/README.md) | copy and convert a file or a device in blocks (GNU dd operands, the records report) (MPL-2.0) |
| [denoise](../../tools/denoise/README.md) | take wind, hum and hiss out of a recording (MPL-2.0) |
| [dig](../../tools/dig/README.md) | asks a name server about a name |
| [discli](../../tools/discli/README.md) | Discord bot commands: send and read messages of a channel, watch it live, run a small reply bot (a bot token; discli login) |
| [drago](../../tools/drago/README.md) | looks inside binary files |
| [drive](../../tools/drive/README.md) | new drives: `drive new NAME [PATH]`, `drive remove NAME`, the list of `f:/ 0:/ r:/` and yours (`~/.cmsh_drives`; `~/.jsh_drives` is still read) |
| [du](../../tools/du/README.md) | says how much room folders and files take |
| [exai](../../tools/exai/README.md) | small AI on the NPU of the phone: `exai faces photo.jpg` finds faces (MPL-2.0; model YuNet, MIT) |
| [fcode](../../tools/fcode/README.md) | a text editor for the terminal with Jex colours, extensions and the compiler's errors (MPL-2.0) |
| [fd](../../tools/fd/README.md) | find files and folders by name: `fd report`, `fd -e pdf`, `fd -t d config` (MPL-2.0) |
| [fedcpk](../../tools/fedcpk/README.md) | For the person who looks after packages: fedcpk check (is the upstream newer), build, test, new; never publishes |
| [files](../../tools/files/README.md) | a few things cp/mv/rm do not: human sizes, an undoable trash can, find duplicate files (MPL-2.0) |
| [format](../../tools/format/README.md) | format Jex code (the formatter of the compiler) |
| [glibc-run](../../tools/glibc-run/README.md) | run a program built for glibc Linux through the loader of the package glibc (glibc-run claude --version) (MPL-2.0) |
| [hash](../../tools/hash/README.md) | makes and checks checksums |
| [image](../../tools/image/README.md) | look at pictures and PDF pages in a window, and prepare pictures for a game (was imgj) (MPL-2.0) |
| [install](../../tools/install/README.md) | copy files and set their mode, make folders (GNU install: -m -d -D -t -v -p) (MPL-2.0) |
| [jash](../../tools/jash/README.md) | the settings of your programs in one file `~/.jash` and the command `jash list / get / set / unset / edit / import / reset` (MPL-2.0) |
| [jbox](../../tools/jbox/README.md) | about 60 small commands in one program: `dir cat grep sort sed find tree rev paste printf base64 sha256sum ...` (MPL-2.0) |
| [jene](../../tools/jene/README.md) | make, build and run a game: `jene -c NAME`, `-b`, `-rc` (the game tool of Jexcmp; needs `cnf install jex`) (MPL-2.0) |
| [jex](../../tools/jex/README.md) | the command of the language: `jex search`, `jex install NAME`, `jex update`, `jex info`, `jex new`, `jex publish` (MPL-2.0) |
| [jexcmp](../../tools/jexcmp/README.md) | the Jex compiler with its standard libraries |
| [jpty](../../tools/jpty/README.md) | run a program on a pseudo terminal (for apps and tests) (MPL-2.0) |
| [jsh](../../tools/jsh/README.md) | (now cmsh; kept for three releases) A small shell for Jex machines: line editing, ghost text, pipes, variables, aliases, scripts |
| [less](../../tools/less/README.md) | read a long text page by page, with search (MPL-2.0) |
| [lint](../../tools/lint/README.md) | the warnings and errors of a Jex build, counted; --strict fails on a w |
| [mailcli](../../tools/mailcli/README.md) | a terminal e-mail client: accounts, sync, inbox, read, send, search, --json; a local cache that works offline (MPL-2.0) |
| [makej](../../tools/makej/README.md) | the build tool: `makej`, `-j N` (many cores, a bar for each job and each core), `init`, `init -pro`, `init -game`, `init -ai` (a project that trains an AI into a `.jw`), `apk`, `pack` (.jc), `dist`, `targets` |
| [mipo](../../tools/mipo/README.md) | the browser: `mipo open` a page of the web (a site, localhost, a file or a folder) in a window of cmf; [who is Mipo](../MIPO.md) (MPL-2.0) |
| [mixsf](../../tools/mixsf/README.md) | mix sounds into one: voice and music, volume, ducking, fades (MPL-2.0) |
| [mnt](../../tools/mnt/README.md) | what is mounted where (MPL-2.0) |
| [mujic](../../tools/mujic/README.md) | a music player with a typing box and a `/` menu: your songs, free songs to fetch, `/find`, `/import`, `/mv` (sort into folders), synced lyrics, `mujic -session` (own tab) |
| [multi](../../tools/multi/README.md) | terminal sessions that stay alive in the background |
| [nc](../../tools/nc/README.md) | talks over a TCP connection |
| [note](../../tools/note/README.md) | short notes, one text file each (MPL-2.0) |
| [prof](../../tools/prof/README.md) | shows which functions of a program use the time |
| [python](../../tools/python/README.md) | Python 3.14 (the official Android ARM64 build) started by a Jex launcher: `python3`, `pip`, ssl, sqlite3 |
| [qrcode](../../tools/qrcode/README.md) | `qrcode TEXT`: makes a QR code in the terminal or as a PNG picture, and reads one (MPL-2.0) |
| [redev](../../tools/redev/README.md) | Apply to register a tool of yours (to be a developer of ex): a form, a file, a mail or an issue |
| [rg](../../tools/rg/README.md) | search for text in code: `rg total`, `rg -e jex total`, `rg -C 2 word` (MPL-2.0) |
| [sci](../../tools/sci/README.md) | numbers with units, constants and conversions |
| [simucli](../../tools/simucli/README.md) | run a program on a simulated ARM64 or x86-64 CPU (ARM32 is planned) and look inside: step, registers, memory; boot a bare program on an empty machine (`simucli demo`). It was called simu86 before 0.5.0 (`simu86` still works for a few releases). Source and releases: [github.com/C2k-studio/simu-cpu](https://github.com/C2k-studio/simu-cpu) |
| [speed](../../tools/speed/README.md) | how fast is the link between two devices (MPL-2.0) |
| [split](../../tools/split/README.md) | cuts a big file into pieces |
| [tar](../../tools/tar/README.md) | the common words of tar (forwards to tarj) |
| [tarj](../../tools/tarj/README.md) | `tarj` makes and opens tar / tar.gz, `gzj` packs one file with gzip |
| [task](../../tools/task/README.md) | The running programs with charts: task list / watch / info / kill; gauges and sparklines of the cpu and the memory; by cpu, memory, pid or time; a ... |
| [todo](../../tools/todo/README.md) | a list of things to do in one text file (MPL-2.0) |
| [trace](../../tools/trace/README.md) | shows every system call a program makes |
| [traceroute](../../tools/traceroute/README.md) | the way to a host, hop by hop (MPL-2.0) |
| [unzip](../../tools/unzip/README.md) | the common words of unzip (forwards to zipj) |
| [vaken](../../tools/vaken/README.md) | look at 3D models (OBJ, STL, PLY, GLB, glTF) in a window: a finger turns, two fingers zoom (MPL-2.0) |
| [view](../../tools/view/README.md) | look at any file: it opens the right tool for the kind (MPL-2.0) |
| [watch](../../tools/watch/README.md) | run a command every few seconds on a screen of its own (MPL-2.0) |
| [wget](../../tools/wget/README.md) | download a file, the common words (forwards to cgate) (MPL-2.0) |
| [whois](../../tools/whois/README.md) | who owns a domain or an address (MPL-2.0) |
| [xtorch](../../tools/xtorch/README.md) | small AI models on the phone, all in Jex: `xtorch train / run / chat / install`; the assistant **xaiorin** (`xr`) runs in the background, answers `xr "question"` and can learn from the shell (off by default) |
| [xxd](../../tools/xxd/README.md) | shows the bytes of a file, and turns such a dump back into bytes |
| [yt-dlp](../../tools/yt-dlp/README.md) | yt-dlp on that Python, for what you may download (mujic `/get ADDRESS` uses it) |
| [zipj](../../tools/zipj/README.md) | `zipj` makes zip files, `unj` opens them (a password, `-f`, `-o`) (MPL-2.0) |
