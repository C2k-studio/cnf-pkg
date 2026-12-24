# Changelog

## Unreleased
* **Added: `apkj completion bash|zsh`**: the script that completes the commands and flags of `apkj` from `apkj --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 9 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.2.2
* `<zipcore>` comes from Jcmp-libs (no local copy).

## 0.2.2
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.2.1 (2026-12-15)
* **Fixed (the standard): an unknown command says so and exits 2** (imgj said the usage and exited 1; apkj exited 2 even for --help: --help / -h / help print the page and exit 0).

## 0.2.0
* **Added:** `apkj build` makes a signed apk of a GL app (`render = "gl"`) with no Android tools: zip (zipj code), the binary AndroidManifest.xml, v1 JAR signing (ECDSA P-256, self-signed certificate, PKCS#7), an embedded classes.dex runner; `apkj manifest`, `apkj key`, `apkj selftest`.
* **Added:** `makej apk` uses apkj when aapt2, ecj, d8, zipalign or apksigner are missing (or `MAKEJ_APKJ=1`).
* **Fixed:** none (first release).
