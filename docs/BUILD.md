# How to build a tool of cnf-pkg

Every tool is one folder `tools/NAME/` with the same files:

```
NAME.jex        the program (and *.j: its own parts)
build.sh        builds _out/NAME
test.sh         builds, then runs the tests of the tool
release.sh      runs the tests, then makes dist/NAME and SHA256SUMS (what a release holds)
VERSION  LATEST  CHANGELOG.md  README.md
```

## What you need
* the compiler `jexcmp` (on the PATH, or `JCMP=/path/jcmp`); `cnf install jexcmp` gets it
* the libraries of the project: `git clone https://github.com/C2k-studio/Jexcmp-libs ~/Jcmp-libs` and `export J2K_PATH=$HOME/Jcmp-libs/libs`
* `python3` for some tests (a pretend app, a pty)

## Build and test one tool
```
export J2K_PATH=$HOME/Jcmp-libs/libs
export JCMP=jexcmp                      # or the full path
cd tools/nc
sh build.sh                             # -> _out/nc
sh test.sh                              # builds and tests
_out/nc --help
```

## Check how far the tools follow the command standard
```
python3 tools/check_gh.py               # a table: version, help, USAGE, --words, a wrong command
python3 tools/check_gh.py nc dig        # only these
```

## How to build a PACKAGE (a program of other people: git, python, jq, nginx ...)

A package is an archive `NAME-VERSION-aarch64.tar.gz` (the folder `usr/`), a line in `pkg/index.json` (name, version, sha256, size, what it needs) and a GitHub release `pkg-NAME` that holds the archive. Two ways to make one:

**1. From the source of the authors, by a recipe (the way we prefer: not leaning on Termux).** A recipe is a short script `pkg/recipes/NAME.sh` (look at `jq.sh`, `make.sh`, `bash.sh`):
```
NAME=jq; VER=1.8.2
. "$(dirname "$0")/lib.sh"                  # DIST, W (a work folder), fetch, untgz, cc ...
cd "$W"; fetch "https://.../jq-$VER.tar.gz" src.tgz; untgz src.tgz; cd jq-$VER
./configure --prefix=/usr CC="$W/bin/clang" && make -j4
mkdir -p "$W/tree/usr/bin"; cp jq "$W/tree/usr/bin/jq"               # only the files of the package, under tree/usr
python3 -I "$HERE/../repack_tree.py" "$NAME" "$VER" "$DIST" pkg-"$NAME" - "$W/tree"
```
Run it on the phone (it needs `cnf install clang python make`):
```
cd ~/cnf-pkg
sh pkg/recipes/jq.sh /sdcard/dist          # -> the .tar.gz and  index-jq.json.frag  in /sdcard/dist  (and jq.source: the sha256 of the source)
```
Test it: `cnf pkg install` from a local list, then `jq --version`. Put the archive in the release `pkg-jq` (`gh release create pkg-jq /sdcard/dist/*.tar.gz`), then
`python3 pkg/recipes/merge.py` puts the fragment into `pkg/index.json`, commit and push. Add a line to `pkg/PACKAGES.md`.
A line `# upstream: github-release OWNER/REPO PREFIX` in the recipe lets the daily check (`upstream.yml`) open a pull request when the authors publish a newer version.

**2. By the build scripts of termux-packages (GitHub Actions).** The workflow `pkg-build.yml` (Run workflow, give the package name) builds it with the build script of termux-packages, the prefix changed to ours, packs it with `pkg/recipes/pack.py` and attaches the archive to a release. Slow (hours for big packages), for what is hard to build by hand (clang, git, python).

What a package must have: a free licence (the licence file inside, `usr/share/doc/NAME/copyright`), a test (`NAME --version` runs), the libraries it needs listed as packages.

## Check that everything agrees
```
python3 tools/check_consistency.py      # VERSION = LATEST = CHANGELOG = versions.txt = the program; the catalog, the README; the libraries of Jcmp-libs (the version of the file = index.txt)
```

## Release (the owner, or with his word)
```
sh tools/_gh/batch_release.sh nc dig    # the version +1, the tests, a commit, a push and a GitHub release for each, one after the other
```
Before it: write what changed in `tools/NAME/CHANGELOG.md` under a heading `## Unreleased`.
`bash tools/check_catalog.sh` checks `tools.txt`, `versions.txt` and the folders; `CHECK_RELEASES=1` also asks GitHub.

## If it fails
| message | what to do |
|---|---|
| `jexcmp: command not found` | set `JCMP` |
| `cannot find library <busy>` | set `J2K_PATH` to `~/Jcmp-libs/libs` |
| `the tests fail` (release.sh) | read the last lines: `tail $TMPDIR/NAME_test.txt` |
| `defined twice` | a tool has its own copy of a library file: use `#import <name>` |

See also **[BUILD-A-PACKAGE.md](BUILD-A-PACKAGE.md)**: a lesson on `cnf build`, how a recipe is made, and the automatic parts (jobs, logs, the source cache, the self test).
