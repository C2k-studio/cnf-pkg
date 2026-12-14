# dig

Ask a name server about a name: A, AAAA, MX, NS, TXT, CNAME, SOA, PTR. For learning how the names of the internet work.

```
dig example.com
dig example.com MX @8.8.8.8
dig +short example.com TXT
dig -x 8.8.8.8
```

The answer shows the server, the status (NXDOMAIN when the name does not exist) and each record with its time to live. Exit codes: 0 answered, 1 no answer or an error from the server, 2 wrong command line. License: MPL-2.0.

## Install
```
cnf install dig
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s dig     # with curl
```

## A short lesson
1. `dig example.com` shows its addresses.
2. `dig example.com MX` shows where its mail goes.
3. `dig +short -x 8.8.8.8` shows the name of an address.
