# whois changelog

## 0.1.0
* **Added:** the first release: `whois NAME` (RFC 3912: a TCP connection to port 43, the name and CRLF, the answer until the server closes). Without `-h` it asks whois.iana.org, then the registry it names (`refer:` or `whois:`), then the registrar (`Registrar WHOIS Server:`), at most 3 servers (checked on the real network: google.com goes IANA, Verisign, MarkMonitor). `-h HOST[:PORT]`, `-p PORT`, `--no-refer`, `-v`, `--words`. Exit 0 an answer, 1 no answer or no connection, 2 wrong words. Test: two fake servers of its own (`test.sh`).
