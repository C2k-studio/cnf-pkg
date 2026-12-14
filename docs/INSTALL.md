# Install

For Android phones with an ARM64 processor. [ภาษาไทย](th/INSTALL.md)

## 1. The app exshell
1. Open [the releases of exshell](https://github.com/C2k-studio/exshell/releases), take the newest, download `exshell.apk`.
2. Open the file. Android asks to allow installing from this source: allow it.
3. Open exshell. You are in the shell (`f:/>` is your home folder).

## 2. The first commands
```
ex doctor              # what is in place, what to do
ex install jexcmp      # the language: compiler, jex and the libraries
ex tools               # what else there is
ex install NAME        # a tool or a program (git, python, nodejs, bash ...)
jex install NAME       # a library of the language (jex list shows them)
```
## 3. Keep it new
```
ex update -n           # only look
ex update              # tools, programs and the app
ex app update          # only the app
```
`ex unstall NAME` removes a tool. `install`, `update` and `unstall` ask y/n first (`-y` does not ask).

## Without the app (Termux or a Linux ARM64 machine)
```
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s -- jexcmp
```
Name the tools you want after `--`; without a name a menu asks. Files are checked with SHA-256.

Something went wrong: [ERRORS.md](ERRORS.md).
