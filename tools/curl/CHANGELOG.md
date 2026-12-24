# curl changelog

## 0.1.2
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.1
* **Added: `curl completion bash|zsh`**: the script that completes the commands and flags of `curl` from `curl --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).

## 0.1.0
* **Added:** the first release: the common curl words (-o -O -s -S -L -f -I -i -X -H -d -u -A -w) forwarded to cgate; the answer goes to standard out when no file is asked for (cgate would make a file); `-k` and a wrong option exit 2; `--words`; test with a stub cgate (`test.sh`, expected words written by hand from the curl manual).
