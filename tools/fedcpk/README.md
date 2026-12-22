# fedcpk

The tool of the person who looks after the packages of `cnf-pkg` (the name: `fedpkg` of Fedora, and our `.cpk`). It is the maintainer's side; `cnf` is the user's side. Design: `docs/design/49-package-recipes.md` of the compiler repository. **It never publishes**: a release is the owner's word.

```
fedcpk check [NAME...] [--json] [--bump]    is the upstream newer? (exit 0 up to date, 1 some are newer, 2 a check failed)
fedcpk build NAME [--dist DIR]              run the recipe on this machine (it needs a compiler): the package and its line of the index go to DIR
fedcpk test NAME [--dist DIR]               unpack it, run its program with --version, compare with the version of the package
fedcpk new NAME KIND ARGS...                a recipe to fill in, from a template
fedcpk help [COMMAND]                       the page of a command (also COMMAND --help);   fedcpk --words   the words for the shell
```
`--repo DIR` (or `$FEDCPK_REPO`, or the folder you are in, or `~/cnf-pkg`) says where `pkg/recipes` is.

A **recipe** is `pkg/recipes/NAME.sh`: the line `NAME=x; VER=y`, the line `# upstream: KIND ARGS` and the steps of the build. KIND:
`github-release OWNER/REPO [TAG-PREFIX]` (the latest release), `html-link URL REGEX` (REGEX has ONE group, for example `jq-([0-9.]+)\.tar\.gz`: the highest version by number, 1.10 is above 1.2), `sqlite-download URL`.

Example (2026-12-14, a real run): `fedcpk check` -> `bash 5.2.37 -> 5.3  NEWER`, `sqlite 3.54.1 -> 3.55.0  NEWER`; `fedcpk check jq --bump`; `fedcpk build jq`; `fedcpk test jq` -> `ok: jq 1.8.2 runs (jq-1.8.2)`.

The scripts `pkg/upstream-check.py` and `pkg/test_upstream.sh` do the same as `check` and stay until this tool is released. Needs the library `cgate` (`jex lib install cgate`) to build. License: MPL-2.0.

## Install
```
cnf install fedcpk
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s fedcpk     # with curl
```

## A short lesson
1. `fedcpk --help` shows every word of the tool.
2. `fedcpk --version` prints the version.
3. `fedcpk --words` lists the words for completion.
