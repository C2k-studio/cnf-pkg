# redev

Apply to register a tool of yours with `ex` (to become a developer of cnf-pkg). `redev` is a form in the terminal: it asks what the maintainer needs, checks every answer, writes a file and shows the way to send it. **It sends nothing by itself** (no account, no password): it opens your mail program or a page for you to press Send.

```
redev                  the form: asks, then writes redev-NAME.txt
redev check FILE.jex   is the // ex-registration: header right?
redev --dev alice --email you@example.com --item mytool --repo alice/mytool \
      --commit 0123456789abcdef0123456789abcdef01234567 --desc "what it does" --route mail -y
```

## What it asks
Your name on GitHub, **your e-mail** (the private code is sent there), the name of the tool, the repository (`owner/name`), the commit (40 characters), what it does, **what it touches** (files, network hosts and why, camera / microphone / location, background), notes for the reader, and how to send:
* `mail` (default): your mail program opens a message to the project address `aichao.cn.co@gmail.com` with the application and your address. The maintainer reads the code and mails the private code to you. The e-mail stays between you and the maintainer.
* `git`: a page of the issue form with the fields filled (**not** your e-mail: an issue is public); the code is written in the issue.
* `file`: only the file; send it when you want.

Then: put the line of the code (`// ex-registration: dev=... item=... app=... key=...`) in the first 5 lines of `NAME.jex`, commit, tell us the commit. `redev check NAME.jex` tells you if the line is well formed. The rules and the five checks are in [REGISTER.md](../../REGISTER.md).

`REDEV_NO_OPEN=1` keeps redev from opening any page or mail program (it only prints the link).

License: MPL-2.0. Build: `JCMP=path sh build.sh`. Test: `sh test.sh`.

## Install
```
cnf install redev
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s redev     # with curl
```

## A short lesson
1. `redev --help` shows every word of the tool.
2. `redev --version` prints the version.
3. `redev --words` lists the words for completion.
