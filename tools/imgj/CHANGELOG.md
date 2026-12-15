# imgj changelog

## 0.2.3 (2026-12-15)
* **Fixed (the standard): an unknown command says so and exits 2** (imgj said the usage and exited 1; apkj exited 2 even for --help: --help / -h / help print the page and exit 0).

## 0.2.2
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.2.1
* **Added:** none.
* **Fixed:** reading a JPEG picture crashed (built without the compiler's optimiser until the compiler is fixed).

## 0.2.0
* **Added:** `imgj scan FILE`: reads the QR code in a PNG or JPEG picture and prints its text (the library `qr` is in the program: all versions, error correction, turned codes).
* **Fixed:** none.

## 0.1.0
* **Added:** `info`, `convert`, `cut` (background flood-fill with a soft edge, trim), `scale`, `meter`, `slice`, `normal` and `credit`; a reader for JPEG (baseline, extended sequential, grey and colour, chroma subsampling with a linear mix, restart markers) and PNG; a writer of PNG with alpha.
* **Fixed:** none (first release). Not yet: progressive JPEG.
