# The list of packages planned for Jaric (2026-10-29)

How: each package is built from the recipes of termux-packages with the prefix of Jaric, on GitHub Actions (aarch64 first, arm later), then put in a release with a SHA-256 and listed in `index.json`. `cnf install NAME` installs it and its dependencies. Sizes are guesses; big ones are downloaded only when asked for.

| Package | What | Why for Jaric | Size | Order |
|---|---|---|---|---|
| **git** (done) | the real git | the owner's workflows (the tool `jgit` was removed on 2026-12-21: use this one) | ~15 MB | 1 |
| **clang** (done: clang 21.1.8, lld, llvm, ndk-sysroot) | C/C++ compiler (+ lld, libc++) | build C code, compare speed with Jex (`bench/`), build other packages | ~150 MB | 2 |
| **python** (done; pip = python-pip) | Python 3 + pip | scripts, data tools, test helpers | ~40 MB | 3 |
| **dropbear** (done) | ssh client and server (and scp) | log in and copy files | ~1 MB | 4 |
| **gh** (done: 2.103.3, the build of Termux repacked) | the GitHub command line: `cnf install gh`, then `gh auth login`; `gh repo clone` also needs `cnf install git`; needs jsh 0.15.4 or newer | the owner asked for it | 13 MB | done |
| **nano** (done: 9.3, the build of Termux repacked; needs `libmagic` 5.46, packaged with it) | the real GNU nano editor; `cnf install nano`; needs `ncurses` and `libandroid-support` (already packages) | the owner asked for a real nano, not a copy of ours | 180 KB (+ 70 KB libmagic) | done |
| **sed** (done: 4.10, the build of Termux repacked) | the real GNU sed: `cnf install sed` | the owner asked (2026-11-30); a text editor of streams | 86 KB | done |
| **openjdk** (java, openjdk-21 in Termux) | the JDK 21 (`javac`, `java`, `jar`) | Java and Kotlin apps, Gradle later; the owner asked for java; `keytool` and `apksigner` (already used by `build_apk.sh` to sign the app from the Termux install) come from this same JDK, so packaging it also lets a phone without Termux's own JDK build and sign the app | ~200 MB | 5 |
| **rust** | rustc + cargo + std | Rust programs; the owner asked for rust | ~700 MB (large; optional) | 6 |
| **bash** (done: 5.2.37, built from the source of GNU bash, recipe `recipes/bash.sh`) | the POSIX shell that some programs need (Claude Code) | scripts of other systems | 1 MB | done |
| **nodejs** (done: 26.13.0-1 with npm 12; -1 = the same files, so that installs made before ex 0.16.2 are made again; the build of Termux repacked; needs c-ares and libicu, made the same way) | node + npm: `cnf install nodejs`; also the way to Claude Code (`npm i -g @anthropic-ai/claude-code`) | web tools, scripts, Claude Code | 20 MB (+ icu 15 MB) | done |
| **dotnet** (the .NET SDK) | `dotnet`, C# and F# | the owner asked (2026-11-30): put dotnet into a package; after openjdk and nodejs | ~200 MB | 7b |
| **sqlite** (done: 3.54.1, built from the source of the authors: `recipes/sqlite.sh`) | the SQLite command line (the library inside) | data apps, until our own `jsql` | 1 MB | done |
| **make** (done: 4.4.1), **ninja** (done: 1.13.2), **jq** (done: 1.8.1): built from the source of the authors (`recipes/NAME.sh`); **cmake** later | build tools and JSON | C projects | 1 MB each | done / cmake: later |
| **ffmpeg** | video and audio tools | convert media, till our own decoders | ~30 MB | 10 |
| **vim / nano / micro** | editors | those who like them | ~5 MB each | 11 |
| **ripgrep, fd, jq, htop, tmux, curl, wget, unzip, xz, zstd** | the usual small tools | work in the terminal | 1-5 MB each | 12 |
| **go, ruby, lua, php, perl** | other languages | on request | 10-100 MB | later |
| **ollama-like runner / llama.cpp** | a model runner in C++ (until `xtorch` has GGUF) | a local assistant early; the owner wants local | ~10 MB + models | after clang |

Rules: free licences only (the licence file travels in the package); one package = one archive + one line in `index.json`; a recipe may be a `.sh` in `recipes/`; every package has a test (`NAME --version` runs on the phone); a page of the list in the README of this repo.
Hard parts: the prefix path is inside the binaries (rebuilding everything with the Jaric prefix is a must); Android 10 needs targetSdk 28 for running them (Jaric has it); rust and java build for hours (GitHub Actions has 6 hours a job: split into steps); some packages need Android-specific patches (termux has them).

**How packages are made now (owner 2026-11-30: do not lean on Termux):** from the source of the authors, built here by a recipe (`pkg/recipes/NAME.sh`, helpers in `lib.sh`, packed by `repack_tree.py`), the sha256 of the fetched source is written next to the build. Still repacked from Termux and to be replaced by own builds: nano, sed, gh, nodejs (+ c-ares, libicu), and the older ones built with the recipes of termux-packages.
