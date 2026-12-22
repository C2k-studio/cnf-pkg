# compass

The compass of the phone, on a radar. Type `compass`: a radar turns, the letters **N E S W** go round it as you turn (N is red), and under it the way in words and degrees (`NE   47°`). The top of the phone is the top of the screen. `q` leaves.

```
compass            the radar until q
compass --once     write the way once (NE 47) and leave; also what a script gets when there is no screen
```

Needs the app **cmf** (it has the compass of the phone: its command `heading`). Without the app it says so.

Built by `sh build.sh`; `sh test.sh` runs the tests (a pretend app answers 47 degrees).

License: MPL-2.0.

## Install
```
cnf install compass
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s compass     # with curl
```

## A short lesson
1. `compass --help` shows every word of the tool.
2. `compass --version` prints the version.
3. `compass --words` lists the words for completion.
