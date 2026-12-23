# For the maker of a tool

For: a person who adds a tool to cnf-pkg. Assumes the layout below.

**Layout:** `tools/` holds only the tools; `extensions/` the extensions of fcode (`fcode -ex NAME`); `install.sh` and `install-NAME.sh` and the list `tools.txt` stay at the root (they have public addresses). A tool lives in `tools/NAME/` (its source, `README.md`, `CHANGELOG.md`, `VERSION`, `LATEST`, `test.sh`, `release.sh`). A release has the tag `NAME-vX.Y.Z` with the file `NAME` and `SHA256SUMS`.
**Writing a tool, an app or a library for the project: [docs/WORK-STANDARD.md](../WORK-STANDARD.md) (Thai: [docs/th/WORK-STANDARD.md](../th/WORK-STANDARD.md)). The guide with every command and examples: [docs/GUIDE.md](../GUIDE.md). The rules every tool follows: [docs/STANDARD.md](../STANDARD.md).**

The old address `github.com/C2k-studio/Jget` leads here.

