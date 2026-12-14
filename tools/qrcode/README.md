# qrcode: make and read QR codes in the terminal

Written in Jex. Makes a QR code from a text, shows it in the terminal (also in exshell) or writes a PNG picture, and reads the code of a PNG picture. The encoder is the library `qr` (`Qr::make`), checked dot by dot against the python module `qrcode` for every strength and several sizes.

```
qrcode "https://example.org"     the code in the terminal: scan it with another phone
echo "some text" | qrcode -      the text from the standard input
qrcode TEXT -o a.png -s 10       a PNG picture, 10 pixels for a dot (default 8)
qrcode TEXT -l H                 the strength: L (7 percent can be lost), M (15, default), Q (25), H (30)
qrcode -r a.png                  read the code of a PNG picture (prints the text)
qrcode --version | --help
```
The mode is chosen for the shortest code: digits only, capital letters and a few signs, or any text (UTF-8, Thai too). Up to about 2900 letters at strength L. A bigger text is refused with a message.

## Install
```
cnf install qrcode
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s qrcode     # with curl
```
Both check the SHA-256 of the file before anything is installed.

## A short lesson
1. `qrcode "hello"` shows a small code; point the camera of a phone at the screen.
2. A link for a friend: `qrcode https://example.org -o link.png`, then send `link.png`.
3. Check a picture: `qrcode -r link.png` prints the text that is inside.

Build: `JCMP=path sh build.sh` (needs jexcmp 1.2.44.0 or newer and the libraries deflate, png and qr: `jex install qr png deflate`). Test: `sh test.sh`. License: MPL-2.0.
