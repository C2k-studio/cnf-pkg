# compass

The compass of the phone, on a radar. Type `compass`: a radar turns, the letters **N E S W** go round it as you turn (N is red), and under it the way in words and degrees (`NE   47°`). The top of the phone is the top of the screen. `q` leaves.

```
compass            the radar until q
compass --once     write the way once (NE 47) and leave; also what a script gets when there is no screen
```

Needs the app **cmf** (it has the compass of the phone: its command `heading`). Without the app it says so.

Built by `sh build.sh`; `sh test.sh` runs the tests (a pretend app answers 47 degrees).
