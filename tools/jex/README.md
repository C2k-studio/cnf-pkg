# jex: the command of the language

`jex` fetches the libraries of the language Jex and keeps the compiler up to date. Tools and apps are the job of `ex`; building a project is the job of `makej`.

```
jex install NAME ...  fetch libraries: then  #import <name>  works
jex list              all the libraries (a * marks the ones here)
jex installed         the ones here
jex remove NAME       remove one
jex lib update        fetch the newer versions of the ones here
jex update            the compiler jexcmp and its Library (through ex)
jex doctor            is the toolchain whole
```
License: MPL-2.0. Build: `JCMP=path sh build.sh`. Test: `sh test.sh`.

## Commands
| command | what it does | example |
|---|---|---|
| `jex install NAME ...` | fetch libraries from the index, check their SHA-256, put them in `~/.j2k/Library` | `jex install png sprite` |
| `jex list` | every library with its version; `*` = installed | `jex list` |
| `jex installed` | only the installed ones | `jex installed` |
| `jex remove NAME` | delete a library | `jex remove png` |
| `jex lib update` | fetch the newer versions of the installed ones | `jex lib update` |
| `jex update` | update the compiler (runs `cnf update jexcmp`) | `jex update` |
| `jex doctor` | is the compiler here, where the libraries are | `jex doctor` |
| `jex help`, `jex --version` | the list of commands, the version | |

The long words `jex lib install NAME`, `jex lib list` ... mean the same.
After `jex install png`, write `#import <png>` in a program. What each library does, with an example: <https://github.com/C2k-studio/Jcmp-libs/tree/main/docs>.

## A short lesson
```
cnf install jexcmp     # the compiler and jex
jex list
jex install png
```

## Install
```
cnf install jex
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s jex
```
