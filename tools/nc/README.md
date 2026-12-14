# nc

Talk over a TCP connection from the keyboard or a pipe: a client, a listener, and a port test. For learning networks.

```
nc example.org 80        connect (type a request, see the answer)
nc -l 9000               wait for one connection
nc -z 192.168.1.5 22     open or not (exit 0 or 1)
printf "ping" | nc -w 3 host 9000
```

Ctrl-D ends what you send. License: MPL-2.0.

## Install
```
cnf install nc
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s nc     # with curl
```

## A short lesson
1. In one terminal: `nc -l 9000`.
2. In another: `printf 'ping' | nc -w 1 127.0.0.1 9000`.
3. `nc -z HOST 22` only says whether the port is open.
