# netscan

Shows which TCP ports are open on a device or a network.

```
netscan 127.0.0.1                 the common ports of this device
netscan 192.168.1.5 -p 22,80,8000-8100
netscan 10.0.0.2 -p all           ports 1-1024
```

**Made for learning.** Every run prints a warning: do not use it against the law; whatever you do with it is yours alone, and the maker is not involved. Names are looked up; there is no limit of ports (`-p full` is 1-65535).

```
netscan example.org -p 22,80,443
netscan 192.168.1.5 --top 20 -v -t 500
netscan 10.0.0.2 -p full --threads 500 --json -o scan.json
```

Options: `-p` ports, `--top N`, `-t MS`, `--threads N`, `-v` closed too, `-o FILE`, `--json`, `--service` / `--no-service`, `--interface ADDRESS`.

Exit codes: 0 done, 2 wrong command line. License: MPL-2.0.

## Install
```
cnf install netscan
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s netscan     # with curl
```

## A short lesson
1. `netscan 127.0.0.1` looks at the common ports of this phone.
2. `netscan 127.0.0.1 -p 8000-8100 -v` looks at a range and shows closed ones too.
