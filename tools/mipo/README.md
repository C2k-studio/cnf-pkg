# mipo: the browser

Mipo (มิโปะ) is a character of this project that works on the net side ([who is Mipo](../../docs/MIPO.md)); this tool is the **browser**: it shows web pages in a window of cmf. Only that: the work of the web is [airn](../airn/README.md), the checks of the net and of its safety are [airc](../airc/README.md).

```
mipo open github.com           a page of the web in the web window of cmf; its console comes here
mipo open localhost:8000       a page of this device
mipo open quiz.html            a file or a folder: served here while the window is open
mipo open ADDRESS -v --log FILE   the requests of the page, on the screen and in a log (a line of JSON each)
mipo log [-n N] | log clear    read the log, empty it
mipo forget                    forget the logins of the web window
```
The words that moved say where they went: `mipo get` is now `airn get`, `mipo scan` is `airc site`. In the future the browser will be an app of its own, with an engine of our own.
License: MPL-2.0.

## Install
```
cnf install mipo
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s mipo     # with curl
```

## A short lesson
1. `mipo --help` shows every word of the tool.
2. `mipo --version` prints the version.
3. `mipo --words` lists the words for completion.
