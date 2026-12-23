# Install on Android (Termux or the app cmf)

For: an owner of an ARM64 Android phone. Assumes nothing.

## With the app cmf (the easiest)
1. Open [the releases of cmf](https://github.com/C2k-studio/CMF-repo/releases), take the newest `cmf.apk`.
2. Open the file; allow installing from this source when Android asks.
3. Open cmf: `cnf` is inside. Then:
```
cnf doctor              # what is in place and what to do
cnf install jexcmp      # the language
cnf tools               # what else there is
```

## With Termux
```
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s -- cnf
```
Name the tools after `--`; with no name a menu asks. Options: `--dir DIR` (default `$PREFIX/bin`), `--version X.Y.Z`, `--list`, `--yes`, `--all`.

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

## Common mistakes
* `install: the tools are made for Linux ARM64`: the phone is not ARM64 (rare); there is no build for it.
* "cannot fetch": no network; see [the errors](../ERRORS.md).
