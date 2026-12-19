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
* the libraries of the project: `git clone https://github.com/C2k-studio/Jcmp-libs ~/Jcmp-libs` and `export J2K_PATH=$HOME/Jcmp-libs/libs`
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
