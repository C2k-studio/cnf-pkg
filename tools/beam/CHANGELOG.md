# beam changelog

## 0.1.3
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.2
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.1
* **Added: `beam completion bash|zsh`**: the script that completes the commands and flags of `beam` from `beam --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).

## 0.1.0
* **Added:** the first release (the name `beam` is a proposal of window C, the owner may rename it): `beam send FILE [-p PORT] [-t SEC]` waits for one device and prints a code `ADDRESS:PORT/TOKEN`; `beam get CODE [-d DIR] [-f]` takes the file. One TCP connection: `BEAM1 TOKEN`, then `OK NAME SIZE SHA256` and the bytes; the receiver checks the size and the sha256 before the file gets its name, never replaces a file without `-f`, refuses a name with a folder part or a dot at the start. A wrong code is refused and the sender goes on waiting (5 tries). Nothing is encrypted. Test: a 300 KB file with every byte value over the loopback, a wrong code, an existing file (`test.sh`).
