# whois changelog

## 0.1.2
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.1
* **Added: `whois completion bash|zsh`**: the script that completes the commands and flags of `whois` from `whois --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 4 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.0
* **Added:** the first release: `whois NAME` (RFC 3912: a TCP connection to port 43, the name and CRLF, the answer until the server closes). Without `-h` it asks whois.iana.org, then the registry it names (`refer:` or `whois:`), then the registrar (`Registrar WHOIS Server:`), at most 3 servers (checked on the real network: google.com goes IANA, Verisign, MarkMonitor). `-h HOST[:PORT]`, `-p PORT`, `--no-refer`, `-v`, `--words`. Exit 0 an answer, 1 no answer or no connection, 2 wrong words. Test: two fake servers of its own (`test.sh`).
