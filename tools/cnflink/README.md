# cnflink

(Before 0.3.0 this tool was called `jearlink`; the old name stays as an alias for one release.)

The apps of the phone from the terminal of the Jaric app: open a link, share a text or a file, pick a file, call, start an app, list the apps, show a notification.

## Commands
```
cnflink -viw https://example.org      # opens it in the app the phone picks
cnflink -snd hello world              # the share sheet of the phone
cnflink -sh ~/pic.png               # share a file
cnflink -pk image                    # the picker of the phone
cnflink -cll 112                      # the dialer
cnflink -ap Camera                    # start an app by name or package
cnflink -aps                          # the apps that can be started (name TAB package)
cnflink -ntf Done "the build is ready"
```

## Install
```
cnf install cnflink
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s cnflink     # with curl 
```
Both check the SHA-256 of the file before anything is installed.

## A short lesson
In the terminal of Jaric: `cnflink -aps` lists the apps, `cnflink -ap Camera` starts one, `cnflink -ntf Done "build ready"` shows a notification when a long command ends: `makej && cnflink -ntf Build ok`.

It talks to the app with `ESC ] 7777 ; intent ; ... BEL` and `ESC ] 7777 ; notify ; ... BEL`, so it works only in the terminal of the Jaric app (needs app 0.0.154 or newer).

License: MPL-2.0.
