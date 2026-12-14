# image: look at pictures, and make pictures for a game

`image` reads a PNG or a JPEG (a photo, a drawing) and writes PNG pictures that a game can use: the background gone, cut to the object, the size of the real object, cut into parts, and a normal map for lit metal. Written in Jex (it has its own JPEG reader). Made for the game Apsis, useful for any game.

## Look at pictures (exshell)
```
image photo.jpg          that picture, in a floating window; n and p go through the pictures of its folder
image u:/DCIM/Camera     the pictures of a folder      (also:  image view FILE ...)
```
Next: `n`, space, the right arrow, or a touch on the right half. Back: `p`, the left arrow, a touch on the left. End: `q`, Esc, or the cross of
the window. PNG and JPEG (not progressive JPEG, not interlaced PNG); a picture larger than 1920 x 1080 is made smaller for the window. It needs
the terminal of exshell (the app draws the picture; 0.1.112 or newer). A file that is called like a command (`info`, `scan` ...): `image view info`.

**PDF and other kinds:** `image doc.pdf` shows a page (`n` and `p` turn the pages, then go on to the next file); GIF, BMP, WebP and HEIF
pictures, and a PNG or JPEG that this tool cannot read (progressive, interlaced), are decoded by the app (Android), which writes the dots to a
file of its own tmp folder. A PNG or JPEG that the tool reads itself needs nothing from the app. The newer exshell (0.1.128 or newer, not released yet) is needed for these.

## Make pictures for a game
```
image info photo.jpg                                    size, and how many dots are see-through
image convert photo.jpg photo.png                       any picture to PNG
image cut photo.jpg rocket.png [--tol 24] [--bg RRGGBB] [--pad 0] [--hard]
                                                       the sky (the colour of the corner, or --bg) goes see-through: it is flood-filled from the
                                                       border, so a white rocket on a white sky keeps its body; the edge is soft (--hard: sharp);
                                                       the picture is trimmed to the object
image scale rocket.png small.png --width 64             also --height N and --factor 0.5
image meter rocket.png ship.png --height-m 110.6 --ppm 8   the object is 110.6 m tall at 8 pixels for a metre (the width follows)
image slice rocket.png stage --at 0.25,0.6              stage_1.png (top 25 %), stage_2.png, stage_3.png: parts to put together in the game
image normal ship.png ship_n.png [--strength 2.0]       a normal map made from the light and the dark of the picture
image scan photo.jpg                                    the text of a QR code in a picture (exit 1 when there is none)
image credit data/art/ship.png --source "NASA Image Library" --license "public domain" [--file CREDITS.md]
                                                       adds one line to the table of credits (do it for every picture you take)
```
* Reads: PNG (all kinds without interlacing) and JPEG (baseline and extended sequential, grey and colour, any chroma subsampling, restart markers). **Not yet:** progressive JPEG (the message says so; save it as baseline or PNG), CMYK, arithmetic coding.
* Writes: PNG with alpha (8 bits, filter none, deflate).
* `cut` works best on a plain sky or a studio background. A picture shot at an angle, with shadows on the sky, or with the same colour in the sky and in the rocket may need a higher `--tol` or a `--bg` colour. Always look at the result.
* Check the **license of a picture** before you use it (NASA pictures are mostly free to use, not the logos). `image credit` writes the line.

```
sh build.sh      # needs jexcmp 1.2.2.0 or newer and the libraries deflate and png (jex install deflate png); JCMP=path chooses the compiler
sh test.sh       # needs python3 with Pillow: the JPEG reader is compared with Pillow, the cut with a known mask
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).

## Install
```
cnf install image
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s image     # with curl 
```
Both check the SHA-256 of the file before anything is installed. Update later with the same command. It takes the place of `imgj` (the same commands).

## A short lesson
1. Get a picture you may use (for example from images.nasa.gov) and look at it: `image info rocket.jpg`.
2. Take the sky away: `image cut rocket.jpg rocket.png`. Open `rocket.png`; if a piece of the rocket is missing, raise `--tol 40`; if sky is left, lower it or give `--bg`.
3. Give it its real size: `image meter rocket.png ship.png --height-m 110 --ppm 8`.
4. For lit metal in a shader: `image normal ship.png ship_n.png`.
5. Write where it came from: `image credit data/art/ship.png --source "images.nasa.gov, name of the picture" --license "public domain"`.
