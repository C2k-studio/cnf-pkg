<p align="center"><img src="docs/banner.svg" alt="cnf-pkg" width="100%"></p>

# cnf-pkg

Small command-line tools written in Jex, and `cnf`, the package tool that installs them: for people who use the Android app cmf, Termux or an ARM64 Linux shell.

## Install
```
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s -- cnf
cnf --version
```
In the app cmf `cnf` is already there. Other platforms and the details: [docs/install](docs/install/README.md).

## A first example
```
dd if=/dev/zero of=z.bin bs=1k count=4      # 4+0 records in / 4+0 records out / 4096 bytes copied
echo hello > a.txt; echo world > b.txt
ar rc lib.a a.txt b.txt                     # pack two files
ar p lib.a b.txt                            # world
```
This example is run by `sh tests/readme_example.sh BINDIR` (BINDIR holds the built `dd` and `ar`).

## What it can do
* **Install and keep tools** (`cnf install`, `update`, `search`, `verify`, `remove`), packages (`.cpk`) and recipes (`cnf build --recipe`); every list is in alphabetical order; every file is checked with SHA-256.
* **84 tools**: a shell (`cmsh`), file tools (`dd`, `install`, `ar`, `du`, `df`, `mnt`, `tar`, `xxd`), the net (`cgate`, `curl`, `whois`, `traceroute`, `beam`), music and films (`mujic`, `afsicli`, `afengine`), the build tools (`makej`, `jexcmp`), and more: the table is in [docs/use/tools.md](docs/use/tools.md).
* **Same words everywhere:** every tool answers `--help`, `--version` and `--words`, prints errors as `name: message` and exits 0, 1 or 2 ([the standard](docs/STANDARD.md)).
* **Does not work yet:** the tools are built for Linux ARM64 only (no x86-64 or Windows package yet); `afengine` plays FLAC and WAV with its own decoder, MP3 and AAC need another player for now; `python` is a package, not a tool.

## What's new

Each tool keeps its own list of changes (`tools/NAME/CHANGELOG.md`, every change a line with the names and the numbers); this is the short list of the last release round (2026-12-24).

* **`completion bash|zsh` in 70 tools** (the words come from `NAME --words`; the CLI standard, section 1).
* **Every loop in the counting form** `for i = a < b; i++` (68 tools; the tests of each pass as before).
* **`cgate -j N`**: files are downloaded side by side (4 by default); 6 files arrive byte for byte, 1.08 s down to 0.46 s.
* **`mailcli` 0.4**: real IMAP and SMTP over TLS, sign-in with OAuth2 (`auth login`, `auth status`).
* **`pixscli` 0.3**: `pixelate`, `convert`, `inspect`, `view` and `sheet` (animation sheets); `afsicli` 0.3: plays inside the line (inline mode); `cmsh` 0.5: edits several lines; `fcode` 0.9.15: brighter colours, tappable key bar, bracket pairs.
* **Fixed:** `beam` and `authcli` / `authj` did not build with the newest compiler (a zero byte inside a text literal is now an error); the tests of `tar`, `unzip`, `wget` and `pixscli` followed an old version number.

## The three doors
* **[Learn](docs/learn/README.md):** lessons from the first command to the shell.
* **[Use](docs/use/README.md):** how to do each thing, and every tool, A to Z.
* **[Install](docs/install/README.md):** one page for each platform.

## Help and contact
Report a problem: jaomiwai@gmail.com or xinhe1212@gmail.com. Thai pages: [docs/th](docs/th/INSTALL.md).

## Contributing
A tool lives in `tools/NAME/` with its source, tests, README and CHANGELOG: [docs/use/make-a-tool.md](docs/use/make-a-tool.md) and [docs/WORK-STANDARD.md](docs/WORK-STANDARD.md).

## License
Mozilla Public License 2.0 for the tools named in [docs/use/licences.md](docs/use/licences.md); the rest of the repository under `LICENSE`.
