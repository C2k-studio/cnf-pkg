# Install

For Android phones with an ARM64 processor. [ภาษาไทย](th/INSTALL.md)

## 1. The app exshell
1. Open [the releases of exshell](https://github.com/C2k-studio/CMF-repo/releases), take the newest, download `exshell.apk`.
2. Open the file. Android asks to allow installing from this source: allow it.
3. Open exshell. You are in the shell (`f:/>` is your home folder).

## 2. The first commands
```
cnf doctor              # what is in place, what to do
cnf install jexcmp      # the language: compiler, jex and the libraries
cnf tools               # what else there is
cnf install NAME        # a tool or a program (git, python, nodejs, bash ...)
jex install NAME       # a library of the language (jex list shows them)
```
## 3. Keep it new
```
cnf update -n           # only look
cnf update              # tools, programs and the app
cnf app update          # only the app
```
`cnf unstall NAME` removes a tool. `install`, `update` and `unstall` ask y/n first (`-y` does not ask).

## Without the app (Termux or a Linux ARM64 machine)
```
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s -- jexcmp
```
Name the tools you want after `--`; without a name a menu asks. Files are checked with SHA-256.

Something went wrong: [ERRORS.md](ERRORS.md).
