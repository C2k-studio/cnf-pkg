# cnf-pkg packages (was cnf-pkg)

Packages for [Jaric](https://github.com/C2k-studio/Jcmp): programs that Jex does not (yet) replace — git, clang, python, ssh, java, rust ...
`cnf install NAME` (or `cnf pkg install NAME`) reads `index.json`, installs what the package needs first, downloads each `.tar.gz`, checks its sha256 and unpacks it into the folder that holds `usr/` (the prefix of Jaric: the packages are built for it, so libraries are found without tricks). `cnf pkg list | search | update | remove NAME` do the rest; the files of a package are listed in `usr/var/lib/jcpkg/NAME.list`. A name that is a tool of cnf-pkg is installed as the tool.

In the index now: git, python (the real CPython 3.14), dropbear, and what they need. `recipes/pack.py` makes the archives, `recipes/merge.py` puts the fragments into `index.json`.

* Built for Jaric's own prefix (not Termux's: Termux binaries have `/data/data/com.termux/...` inside them).
* Architectures: `aarch64` first, `arm` later.
* Big packages (clang, java, rust) are downloaded only when asked for; `jc` shows the size first.

## rust (in the index: `cnf install rust`)
`recipes/rust.sh` packs the official Rust builds for aarch64 musl (rustc 1.100.1, cargo, rustdoc, the standard library) with the musl loader of
Alpine Linux, under any prefix. Tried on an Android 10 phone: compile and run, `cargo` with crates from crates.io (build scripts and a proc
macro), `cargo search` without a proxy, `rustc --test`, installed by `cnf pkg install` from a local list. Programs it makes are static.
The files are in the release `pkg-rust` (`rust-1.100.1-aarch64.tar.gz`, 250 MB, 740 MB unpacked); the line for `index.json` is
`index-rust-1.100.1.json`. Not covered: crates that need a C compiler (`cnf install clang` is a way, not tried). Names are looked up with the servers of `usr/lib/rust/etc/resolv.conf`.

## Files
* `index.json` — the list of packages (format in `SPEC.md`). Written by the build, never by hand.
* `recipes/NAME.sh` — how a package is built (a build script of termux-packages with the Jaric prefix).
* `.github/workflows/build.yml` — builds the packages on GitHub Actions and attaches them to a release.

See [PACKAGES.md](PACKAGES.md) for the list of packages that are planned (git, clang, python, dropbear (ssh), java (openjdk), rust, node, sqlite, ffmpeg and the usual small tools) and in what order.

## Status
Started 2026-10-29. Nothing is published yet: the first goal is `git`, then `clang`, `python`, `dropbear` (ssh).

The packages were in the repository Jcmp-pkg until 2026-11-27; it was removed after every file was moved here with the same SHA-256. The releases `pkg-rust` hold a build of rust 1.99.1 that is not in the index yet.
