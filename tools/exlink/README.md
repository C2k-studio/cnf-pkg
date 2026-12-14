# exlink

(Before 0.3.0 this tool was called `jearlink`; the old name stays as an alias for one release.)

The apps of the phone from the terminal of the Jaric app: open a link, share a text or a file, pick a file, call, start an app, list the apps, show a notification.

## Commands
```
exlink -viw https://example.org      # opens it in the app the phone picks
exlink -snd hello world              # the share sheet of the phone
exlink -sh ~/pic.png               # share a file
exlink -pk image                    # the picker of the phone
exlink -cll 112                      # the dialer
exlink -ap Camera                    # start an app by name or package
exlink -aps                          # the apps that can be started (name TAB package)
exlink -ntf Done "the build is ready"
```

## Install
```
cnf install exlink
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s exlink     # with curl 
```
Both check the SHA-256 of the file before anything is installed.

## A short lesson
In the terminal of Jaric: `exlink -aps` lists the apps, `exlink -ap Camera` starts one, `exlink -ntf Done "build ready"` shows a notification when a long command ends: `makej && exlink -ntf Build ok`.

It talks to the app with `ESC ] 7777 ; intent ; ... BEL` and `ESC ] 7777 ; notify ; ... BEL`, so it works only in the terminal of the Jaric app (needs app 0.0.154 or newer).

License: MPL-2.0.
