# hash

Checksums of files and text: md5, sha1, sha256 (the default), sha512, crc32; check a file against a value; say what kind a hash looks like.

```
hash file.zip
hash -a all file.zip
hash -c ba7816bf... -s abc
hash --identify 5d41402abc4b2a76b9719d911017c592
echo hi | hash -a md5 -
```

md5 and sha1 are broken for security: use them only to see that two files are the same. A tool for learning how hashes look and work; it does not guess passwords. License: MPL-2.0.

## Install
```
cnf install hash
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s hash     # with curl
```

## A short lesson
1. `hash -s abc` prints the sha256 of a text.
2. `hash -a all FILE` prints every kind for a file.
3. `hash -c HEX FILE` checks a download (exit 0 when it matches).
