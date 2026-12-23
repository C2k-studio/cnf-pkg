# Install on Linux ARM64

For: a person with an ARM64 Linux machine (a board, a server, a phone shell). Assumes `curl` and `sh`.

```
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s -- cnf
```
The default folder is `~/.local/bin` (put it in `PATH`); `--dir DIR` chooses another.

## Check
```
cnf --version
dd --version        # if you installed dd
```
Every file is checked with its SHA-256 before it is put in place; a file that does not match is refused and nothing is left behind.

## Update and remove
```
cnf update -n       # only look
cnf update          # asks y/n; -y does not ask
cnf unstall NAME    # take one tool away
```
