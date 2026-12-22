# whois: who owns a domain or an address

```
whois NAME                 ask IANA, then the registry it names, then the registrar
whois -h HOST[:PORT] NAME  ask this server        --no-refer  do not follow the referral        -v  say each server
```
RFC 3912. Exit 0 an answer, 1 no answer, 2 wrong words. License: MPL-2.0. Test: `sh test.sh` (python3 makes the fake servers).
