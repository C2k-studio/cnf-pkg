# cgate

Download files from the web. A small program written in Jex: URLs, a progress bar, HTTPS (TLS 1.3 with the check of the certificate), mirrors. Since 1.0.0 **cgate only downloads**; the tools and the libraries are installed by [jc](../jc/README.md).

```
cgate https://example.com/file.tar.gz          save it here, named file.tar.gz
cgate URL -o other.name                        save it with another name   (-o - : write it to the screen)
cgate -q URL                                   no progress bar
cgate URL URL ...                              several files, each under its own name
cgate -P DIR URL ...                           put the files into the folder DIR (made when missing)
cgate -l LIST                                  the addresses are in the file LIST (one a line, # starts a comment)
cgate -r N URL                                 try again up to N times when a download fails
cgate 'URL1|URL2'                              a mirror: the second is tried when the first fails
cgate -x URL                                   make any file executable (scripts and programs already are)
cgate -m URL                                   a song from a link goes to ~/music (mujic plays it)
cgate -sh URL [args]  /  cgate -jsh URL         download a script and run it at once (sh / jsh)
cgate untar FILE [DIR]                         open a .tar or a .tar.gz
cgate --install [DIR]  /  cgate --update        put this program in your commands folder / replace it by the latest release
```

Tools and libraries: `cnf install NAME`, `cnf update`, `cnf unstall NAME`, `cnf tools`, `jex install NAME`. (The old forms `cgate tool ...` and `cgate -li ...` are sent to `ex` and `jex`.)

## The everyday commands
| You want to | Type |
|---|---|
| save a file | `cgate LINK` (it says the name and the size) |
| save it under another name | `cgate LINK -o NAME` |
| see it | `cgate LINK -o -` |
| give it to another program | `cgate LINK \| sh` |
| run a script from the web | `cgate -sh LINK` |

## A command written for curl
Write `cgate` where it says `curl`:
```
curl -fsSL https://example.com/install.sh | sh
cgate -fsSL https://example.com/install.sh | sh
```
`-f -s -S -L -O -o -I -i -X -H -d -u -A -w -r`, bundled or long (`--silent`, `--output`), in any order. `-k` is refused: the certificate of a server is always checked.

**Limit:** cgate speaks TLS 1.3 only. A server without it (for example `registry.npmjs.org`) answers "the server sent an alert"; there a system `curl` is needed.

At a terminal `cgate LINK` saves the file under the name in the address and says so (`saved main.zip (2.4 MB)`); to see a page instead, use `cgate LINK -o -`.

* A progress bar (percent, size, speed) is drawn when the error output is a terminal. A file is written as it arrives (any size, any bytes) and renamed when it is whole.
* `http://` and `https://` addresses are fetched by cgate itself (DNS, TLS 1.3 with the check of the certificate, HTTP/1.1, redirects, chunked answers); `file://`, `ftp://` and servers that only know older protocols by `curl`, or `wget` when there is no `curl`.
  The trusted roots are the system's (Termux: `$PREFIX/etc/tls/cert.pem`) or the file in `J2K_CA`. The TLS code is new and has not been audited.
* Libraries: the index is a text file (`NAME VERSION URL SHA256`), several indexes can be given (`JGET_INDEX`, mirrors); the checksum is checked before anything is installed.
  The default index is [Jcmp-libs](https://github.com/C2k-studio/Jexcmp-libs). Libraries go to `~/.j2k/Library` (`JGET_LIB`).

## cgate as a curl (1.1.0)
A request with a method, headers and a body; the answer goes to the screen:
```
cgate -d name=ann -d age=31 https://example.com/form                  # a POST (a body makes it a POST); two -d are joined with &
cgate -X PUT -H "Content-Type: application/json" -d @data.json URL      # -d @file reads a file, -d @- the keyboard
cgate -I URL                  # the head only          cgate -i URL     # the head, then the body
cgate -u me:secret URL        # Basic authorization    cgate -A "my app" URL
cgate -f URL                  # a code of 400 or more is an error (exit 22), as curl -f
cgate --no-location URL       # do not follow redirects (they are followed by default)
cgate -w x URL                # the HTTP code after the body    cgate -o answer.txt URL
```
Without these options `cgate URL` is a download with a progress bar, as before.

## Install

```
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install-cgate.sh | sh
```

(Linux ARM64, for example Termux; the program is one file.) `cgate --version` shows the version.

## Build

cgate is written in Jex and needs the compiler `jexcmp` (0.9.187 or newer) with its library: `jexcmp tools/cgate/cgate.jex -o cgate`. `tools/cgate/test.sh` builds it and runs the tests (it needs `python3` for a local web server).

## Tools of cnf-pkg

`cgate tool list` shows them and `cgate tool fcode` (or several: `cgate tool cmsh jbox makej`) puts them next to cgate, after a check of their SHA-256. No curl and no `sh` script are needed, so it works inside the Jaric app too.

## Install
```
cgate --install                                                       # a cgate you already have puts itself in your commands folder
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s cgate     # with curl, the first time
```
Update later with `cgate --update`. In cmsh: `cnf install cgate`.

## A short lesson
1. Fetch a file: `cgate https://example.com/file.zip` (a bar shows the progress; `-q` hides it, `-o name` names the file).
2. See the tools: `cgate tool list`; get one: `cgate tool mujic` (more than one: `cgate tool cmsh jbox makej`).
3. Libraries of the language: `cgate -li list`, `cgate -li install deflate`, then `#import <deflate>`.
4. Open an archive: `cgate untar FILE.tar.gz`.
5. A script from the net: `cgate -sh URL` or `cgate -jsh URL` shows the first lines and asks before it runs (`jaric setting`: run scripts from the net).

License: the license of the repository (the file `LICENSE` at the root of cnf-pkg). Build: `J2K_PATH=path sh build.sh` (the library deflate). Test: `sh test.sh`.

## Two clear modes (0.5.0)
* `cgate get URL... [-j N] [-P DIR] [-q]`: several files at once, N at a time (4 if not said). On a screen a line for each file (name, bar, percent, size, speed, time left) and one for the whole; each file is downloaded by its own process, so one bad server does not stop the others. On a screen only the bars are drawn (no radar, no spinner; owner, 2026-12-22); `--look wave|stream` still draws a picture over them.
* `cgate check URL... [-j N]`: a HEAD request to each address, all at once: the code, the size and the address; exit 1 when one is not good (not 2xx). Nothing is downloaded.
Both use the library libcgate (`#import <cgate>`, Jcmp-libs, docs/cgate.md there); the bar is drawn there, no longer in the standard library of the compiler.

## The commands (0.6.0, the shape of gh)
| Command | What it does |
|---|---|
| `cgate get URL... [-j N] [-P DIR] [-q]` | download (one or many, N at a time); `cgate URL` is the short form |
| `cgate check URL... [-j N]` | is it there, how big (HEAD, all at once) |
| `cgate request URL [FLAGS]` | one request, the answer to the screen (curl's way) |
| `cgate run [--shell sh\|cmsh] URL [ARGS]` | get a script and run it |
| `cgate help [COMMAND]` / `COMMAND --help` / `--words` | the page of a command / the words for the shell |
Every flag has a long word (`--output --dir --jobs --retry --exec --quiet --method --header --data --user --agent --head --include --fail --write-out`). The old forms (`-sh`, `-jsh`, `-m`, `untar`, `--install`, `--update`) work for three releases and name the new form.
