# speed changelog

## 0.1.2
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.1
* **Added: `speed completion bash|zsh`**: the script that completes the commands and flags of `speed` from `speed --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 2 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.0
* **Added:** the first release (the name `speed` is a proposal of window C): `speed serve [-p PORT] [-1]` and `speed test [-r] [-t SEC] HOST[:PORT]`: a TCP stream of 1 to 60 seconds, up to the server or down (-r), the result in Mbit/s. Test: loopback, both ways, the bytes the client sent equal the bytes the server counted.
