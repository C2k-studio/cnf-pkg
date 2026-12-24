// pix2d 0.2.0 -- a 2.5D pixel engine: stacks of flat slices drawn one above the other (sprite stacking), on the CPU.   #import <pix2d>   (license: MPL-2.0)
//   using Pix2d;   // the short form
//   Result<Stack, Error> r = Pix2d::from_ascii(text);          // a stack written with characters (.ascii, see below)
//   Frame f = Frame::make(16, 16);   f.clear(0);                // a picture: w * h dots, each 0xRRGGBBAA
//   s.draw(@f, 8, 12);                                          // slice 0 at the bottom, every slice `layer` dots higher
// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// 0.1.0 (step X0 of docs/PLAN.md): the Stack (w x h x n dots in String px, 4 bytes each: red, green, blue, alpha, slice after slice),
// the reader of .ascii files and of PNG strips, a Frame to draw on and Stack::draw at angle 0, scale 1. Rotation, shading and outline come in 0.2.0.
//
// The .ascii file (a text a person can write):
//   pix2d-ascii 1
//   size 4 4 2            W H N  (slice 0 is the bottom)
//   height 3              how many dots one slice goes up (optional, default 1)
//   palette
//     . = transparent
//     r = #d03030
//   end
//   slice 0
//   .rr.
//   ...                   exactly H lines of W characters
//   slice 1
//   ...
// A line that starts with `#` is a note, and so is the end of a line after two blanks and a `#` (not inside a picture line). A character that is not in the palette is an error that names the line and the column.
#import <png>

// a picture to draw on: w * h dots, each dot 0xRRGGBBAA (alpha 0 = empty)
struct Frame {
    i64 w;
    i64 h;
    i64[] px;

    static Frame make(i64 w, i64 h) {
        Frame f;
        f.w = w;
        f.h = h;
        f.px = arr(w * h + 1);
        for i = 0 < (w * h); i++ { f.px.push(0); }
        return f;
    }
    void free(self) { self.px.free(); }
    // the picture as text for a terminal: one character per dot by its brightness; `ramp` goes from dark to bright (for example " .:-=+*#%@"); an empty dot is a blank
    String to_ascii(self, String ramp) {
        String o = "";
        for y = 0 < self.h; y++ {
            for x = 0 < self.w; x++ {
                i64 c = self.px[y * self.w + x];
                if (c & 255) == 0 { o.push(' '); continue; }
                i64 lum = (((c >> 24) & 255) * 30 + ((c >> 16) & 255) * 59 + ((c >> 8) & 255) * 11) / 100;
                i64 k = lum * (ramp.len - 1) / 255;
                o.push(ramp[k]);
            }
            o.push('\n');
        }
        return o;
    }
    // the picture for a colour terminal: every dot two blanks with the colour of the dot as the background (ESC [ 48 ; 2 ; r ; g ; b m)
    String to_ansi(self) {
        String o = "";
        for y = 0 < self.h; y++ {
            for x = 0 < self.w; x++ {
                i64 c = self.px[y * self.w + x];
                if (c & 255) == 0 { o.append("  "); continue; }
                o.append("\x1b[48;2;" + stg((c >> 24) & 255) + ";" + stg((c >> 16) & 255) + ";" + stg((c >> 8) & 255) + "m  \x1b[0m");
            }
            o.push('\n');
        }
        return o;
    }
    // the picture as a PNG file (the bytes in a String; write it with Fs::write_bytes): every dot is `scale` x `scale` dots, an empty dot gets the colour `bg` (0xRRGGBB);
    // the data are not squeezed (stored blocks of deflate): the file is about the size of the picture, valid for every reader. 8 bits, red green blue.
    String to_png(self, i64 scale, i64 bg) {
        i64 w = self.w * scale;
        i64 h = self.h * scale;
        String raw = "";
        for y = 0 < h; y++ {
            raw.push((char)0);                                         // the filter of the row: none
            for x = 0 < w; x++ {
                i64 c = self.px[(y / scale) * self.w + (x / scale)];
                i64 r = (c >> 24) & 255;
                i64 g = (c >> 16) & 255;
                i64 b = (c >> 8) & 255;
                i64 a = c & 255;
                if a == 0 { r = (bg >> 16) & 255; g = (bg >> 8) & 255; b = bg & 255; }
                raw.push((char)r);
                raw.push((char)g);
                raw.push((char)b);
            }
        }
        // zlib: 78 01, stored blocks of at most 65535 bytes, the Adler-32 of the data
        String z = "";
        z.push((char)120);
        z.push((char)1);
        i64 at = 0;
        i64 a1 = 1;
        i64 a2 = 0;
        for i = 0 < raw.len; i++ { a1 = (a1 + (raw[i] & 255)) % 65521; a2 = (a2 + a1) % 65521; }
        while at < raw.len || raw.len == 0 {
            i64 n = raw.len - at;
            if n > 65535 { n = 65535; }
            i64 last = 0;
            if at + n >= raw.len { last = 1; }
            z.push((char)last);
            z.push((char)(n & 255));
            z.push((char)((n >> 8) & 255));
            z.push((char)((65535 - n) & 255));
            z.push((char)(((65535 - n) >> 8) & 255));
            for i = 0 < n; i++ { z.push(raw[at + i]); }
            at += n;
            if last == 1 { break; }
        }
        i64 ad = (a2 << 16) | a1;
        z.push((char)((ad >> 24) & 255)); z.push((char)((ad >> 16) & 255)); z.push((char)((ad >> 8) & 255)); z.push((char)(ad & 255));
        String o = "";
        o.push((char)137); o.append("PNG"); o.push((char)13); o.push((char)10); o.push((char)26); o.push((char)10);
        String ih = "";
        pix_put32(ih, w); pix_put32(ih, h);
        ih.push((char)8); ih.push((char)2); ih.push((char)0); ih.push((char)0); ih.push((char)0);
        pix_chunk(o, "IHDR", ih);
        pix_chunk(o, "IDAT", z);
        pix_chunk(o, "IEND", "");
        return o;
    }
    void clear(self, i64 c) { for i = 0 < self.px.len; i++ { self.px[i] = c; } }
    void set(self, i64 x, i64 y, i64 c) {
        if x < 0 || y < 0 || x >= self.w || y >= self.h { return; }
        self.px[y * self.w + x] = c;
    }
    i64 get(self, i64 x, i64 y) {
        if x < 0 || y < 0 || x >= self.w || y >= self.h { return 0; }
        return self.px[y * self.w + x];
    }
    // the picture as text: one character per dot, "." for an empty dot, a letter for a colour (a, b, c ... in the order of the first appearance)
    String to_text(self) {
        String o = "";
        i64[] seen = arr(16);
        for y = 0 < self.h; y++ {
            for x = 0 < self.w; x++ {
                i64 c = self.px[y * self.w + x];
                if (c & 255) == 0 { o.push('.'); continue; }
                i64 k = 0 - 1;
                for q = 0 < seen.len; q++ { if seen[q] == c { k = q; } }
                if k < 0 { seen.push(c); k = seen.len - 1; }
                o.push((char)('a' + k));
            }
            o.push('\n');
        }
        return o;
    }
}

struct Stack {
    i64 w;
    i64 h;
    i64 n;
    i64 layer;                  // how many dots one slice goes up when drawn
    String px;                  // w * h * n * 4 bytes: slice 0 first, each slice row by row from the top; red, green, blue, alpha

    void free(self) { self.px.free(); }
    i64 red(self, i64 z, i64 x, i64 y) { return self.px[((z * self.h + y) * self.w + x) * 4] & 255; }
    i64 green(self, i64 z, i64 x, i64 y) { return self.px[((z * self.h + y) * self.w + x) * 4 + 1] & 255; }
    i64 blue(self, i64 z, i64 x, i64 y) { return self.px[((z * self.h + y) * self.w + x) * 4 + 2] & 255; }
    i64 alpha(self, i64 z, i64 x, i64 y) { return self.px[((z * self.h + y) * self.w + x) * 4 + 3] & 255; }
    // the dot as 0xRRGGBBAA
    i64 rgba(self, i64 z, i64 x, i64 y) {
        return (self.red(z, x, y) << 24) | (self.green(z, x, y) << 16) | (self.blue(z, x, y) << 8) | self.alpha(z, x, y);
    }

    // draw with the corner of slice 0 (its top left dot) at (x0, y0): slice z goes z * layer dots up; a later slice covers an earlier one
    void draw(self, Frame^ f, i64 x0, i64 y0) {
        for z = 0 < self.n; z++ {
            for y = 0 < self.h; y++ {
                for x = 0 < self.w; x++ {
                    if self.alpha(z, x, y) != 0 { f^.set(x0 + x, y0 + y - z * self.layer, self.rgba(z, x, y)); }
                }
            }
        }
    }
}


// ---- 0.2.0 (step X1): rotation, scale, shading, outline. Whole numbers only (a table of sine in 1/1024), so every machine draws the same dots.
String pix_sintab() { return "0,18,36,54,71,89,107,125,143,160,178,195,213,230,248,265,282,299,316,333,350,367,384,400,416,433,449,465,481,496,512,527,543,558,573,587,602,616,630,644,658,672,685,698,711,724,737,749,761,773,784,796,807,818,828,839,849,859,868,878,887,896,904,912,920,928,935,943,949,956,962,968,974,979,984,989,994,998,1002,1005,1008,1011,1014,1016,1018,1020,1022,1023,1023,1024,1024"; }
i64[] pix_sin_cache;
bool pix_sin_ready;
// sin(a degrees) * 1024, rounded; a is any whole number
i64 pix_sin(i64 a) {
    if !pix_sin_ready {
        String[] p = pix_sintab().split(",");
        pix_sin_cache = arr(100);
        for i = 0 < p.len; i++ { pix_sin_cache.push(p[i].to_int()); }
        pix_sin_ready = true;
    }
    i64 m = a % 360;
    if m < 0 { m += 360; }
    if m <= 90 { return pix_sin_cache[m]; }
    if m <= 180 { return pix_sin_cache[180 - m]; }
    if m <= 270 { return 0 - pix_sin_cache[m - 180]; }
    return 0 - pix_sin_cache[360 - m];
}
i64 pix_cos(i64 a) { return pix_sin(a + 90); }
// the colour 0xRRGGBBAA with its red, green and blue multiplied by pct / 100
i64 pix_shade(i64 c, i64 pct) {
    i64 r = ((c >> 24) & 255) * pct / 100;
    i64 g = ((c >> 16) & 255) * pct / 100;
    i64 b = ((c >> 8) & 255) * pct / 100;
    if r > 255 { r = 255; }
    if g > 255 { g = 255; }
    if b > 255 { b = 255; }
    return (r << 24) | (g << 16) | (b << 8) | (c & 255);
}


// ---- the PNG writer: the CRC-32 of a chunk and the chunk itself
i64[] pix_crc_table;
bool pix_crc_ready;
void pix_put32(String o, i64 v) { o.push((char)((v >> 24) & 255)); o.push((char)((v >> 16) & 255)); o.push((char)((v >> 8) & 255)); o.push((char)(v & 255)); }
i64 pix_crc(String data) {
    if !pix_crc_ready {
        pix_crc_table = arr(300);
        for n = 0 < 256; n++ {
            i64 c = n;
            for k = 0 < 8; k++ { if (c & 1) != 0 { c = 3988292384 xor (c >> 1); } else { c = c >> 1; } }
            pix_crc_table.push(c);
        }
        pix_crc_ready = true;
    }
    i64 c = 4294967295;
    for i = 0 < data.len; i++ { c = pix_crc_table[(c xor (data[i] & 255)) & 255] xor (c >> 8); }
    return c xor 4294967295;
}
void pix_chunk(String o, String tag, String body) {
    pix_put32(o, body.len);
    String tb = tag + body;
    o.append(tb);
    pix_put32(o, pix_crc(tb));
}


// a little-endian 32 bit number at `at` of the bytes of a String
i64 pix_le32(String d, i64 at) { return (d[at] & 255) | ((d[at + 1] & 255) << 8) | ((d[at + 2] & 255) << 16) | ((d[at + 3] & 255) << 24); }
// a drawn stack: a picture and the dot of it where the stack stands (ox, oy: the middle of the bottom slice)
struct Sprite {
    Frame f;
    i64 ox;
    i64 oy;
    void free(self) { self.f.free(); }
    // copy the dots that are not empty onto `to`, the standing dot at (x, y)
    void draw(self, Frame^ to, i64 x, i64 y) {
        for sy = 0 < self.f.h; sy++ {
            for sx = 0 < self.f.w; sx++ {
                i64 c = self.f.px[sy * self.f.w + sx];
                if (c & 255) != 0 { to^.set(x - self.ox + sx, y - self.oy + sy, c); }
            }
        }
    }
    // a dot that is empty and touches (up, down, left, right) a dot that is not empty becomes `color` (inside the picture; the picture has a margin of one scale)
    void outline(self, i64 color) {
        i64[] add = arr(64);
        for sy = 0 < self.f.h; sy++ {
            for sx = 0 < self.f.w; sx++ {
                if (self.f.get(sx, sy) & 255) != 0 { continue; }
                if (self.f.get(sx - 1, sy) & 255) != 0 || (self.f.get(sx + 1, sy) & 255) != 0 || (self.f.get(sx, sy - 1) & 255) != 0 || (self.f.get(sx, sy + 1) & 255) != 0 {
                    add.push(sy * self.f.w + sx);
                }
            }
        }
        for i = 0 < add.len; i++ { self.f.px[add[i]] = color; }
        add.free();
    }
}

struct Render {
    // the same picture as stack(), looked at more closely: every dot of the picture is looked up sub x sub times inside its cell and gets the colour that most of
    // the samples have (an empty dot when fewer than half of the samples are lit): the edges of a turned stack are smoother and the holes of the 45 degrees picture are
    // gone. sub = 1 is stack(). At 0, 90, 180 and 270 degrees the result is the same as stack() (all the samples of a cell fall in one dot).
    static Sprite smooth(Stack^ s, i64 angle, i64 scale, i64 dark, i64 sub) {
        if sub < 2 { return Render::stack(s, angle, scale, dark); }
        i64 size = (s^.w + s^.h) * scale + 2 * scale;
        i64 up = s^.n * s^.layer * scale;
        Sprite sp;
        sp.f = Frame::make(size, size + up);
        sp.f.clear(0);
        sp.ox = size / 2;
        sp.oy = size / 2 + up;
        i64 cs = pix_cos(angle);
        i64 sn = pix_sin(angle);
        i64 px0 = s^.w / 2;
        i64 py0 = s^.h / 2;
        i64 ex = s^.w - 1 - px0;
        i64 ey = s^.h - 1 - py0;
        i64 r2 = 0;
        for cy = 0 < 2; cy++ {
            for cx = 0 < 2; cx++ {
                i64 ddx = px0;
                if cx == 1 { ddx = ex; }
                i64 ddy = py0;
                if cy == 1 { ddy = ey; }
                if ddx * ddx + ddy * ddy > r2 { r2 = ddx * ddx + ddy * ddy; }
            }
        }
        i64 rad = 1;
        while rad * rad < r2 { rad += 1; }
        i64 total = sub * sub;
        i64[] seen = arr(16);
        i64[] cnt = arr(16);
        for q = 0 < 16; q++ { seen.push(0); cnt.push(0); }
        for z = 0 < s^.n; z++ {
            i64 pct = 100;
            if dark < 100 && s^.n > 1 { pct = dark + (100 - dark) * z / (s^.n - 1); }
            for ry = (0 - rad) < (rad + 1); ry++ {
                for rx = (0 - rad) < (rad + 1); rx++ {
                    i64 kinds = 0;
                    i64 lit = 0;
                    for iy = 0 < sub; iy++ {
                        for ix = 0 < sub; ix++ {
                            i64 fx = rx * 1024 + ((2 * ix + 1) * 512) / sub - 512;
                            i64 fy = ry * 1024 + ((2 * iy + 1) * 512) / sub - 512;
                            i64 x = ((((fx * cs + fy * sn) >> 10) + 512) >> 10) + px0;
                            i64 y = ((((fy * cs - fx * sn) >> 10) + 512) >> 10) + py0;
                            if x < 0 || y < 0 || x >= s^.w || y >= s^.h { continue; }
                            if s^.alpha(z, x, y) == 0 { continue; }
                            lit += 1;
                            i64 c0 = s^.rgba(z, x, y);
                            i64 found = 0 - 1;
                            for q = 0 < kinds; q++ { if seen[q] == c0 { found = q; } }
                            if found < 0 { seen[kinds] = c0; cnt[kinds] = 1; kinds += 1; } else { cnt[found] += 1; }
                        }
                    }
                    if lit * 2 < total || kinds == 0 { continue; }
                    i64 best = 0;
                    for q = 1 < kinds; q++ { if cnt[q] > cnt[best] { best = q; } }
                    i64 c = pix_shade(seen[best], pct);
                    i64 bx = sp.ox + rx * scale;
                    i64 by = sp.oy + ry * scale - z * s^.layer * scale;
                    for qy = 0 < scale; qy++ { for qx = 0 < scale; qx++ { sp.f.set(bx + qx, by + qy, c); } }
                }
            }
        }
        return sp;
    }

    // the stack turned by `angle` degrees (around the dot (w / 2, h / 2)), every dot a block of scale x scale, shaded from `dark` percent (the bottom slice) to 100 percent (the top
    // slice) when dark < 100. The picture has a margin of `scale` dots on every side.
    static Sprite stack(Stack^ s, i64 angle, i64 scale, i64 dark) {
        i64 size = (s^.w + s^.h) * scale + 2 * scale;
        i64 up = s^.n * s^.layer * scale;
        Sprite sp;
        sp.f = Frame::make(size, size + up);
        sp.f.clear(0);
        sp.ox = size / 2;
        sp.oy = size / 2 + up;
        i64 cs = pix_cos(angle);
        i64 sn = pix_sin(angle);
        i64 px0 = s^.w / 2;
        i64 py0 = s^.h / 2;
        // for every dot of the turned picture look where it comes from (the opposite turn): no holes and no dots that fall on each other, at any angle
        i64 ex = s^.w - 1 - px0;
        i64 ey = s^.h - 1 - py0;
        i64 r2 = 0;
        for cy = 0 < 2; cy++ {
            for cx = 0 < 2; cx++ {
                i64 ddx = px0;
                if cx == 1 { ddx = ex; }
                i64 ddy = py0;
                if cy == 1 { ddy = ey; }
                if ddx * ddx + ddy * ddy > r2 { r2 = ddx * ddx + ddy * ddy; }
            }
        }
        i64 rad = 0;
        while rad * rad < r2 { rad += 1; }
        for z = 0 < s^.n; z++ {
            i64 pct = 100;
            if dark < 100 && s^.n > 1 { pct = dark + (100 - dark) * z / (s^.n - 1); }
            for ry = (0 - rad) < (rad + 1); ry++ {
                for rx = (0 - rad) < (rad + 1); rx++ {
                    i64 x = ((rx * cs + ry * sn + 512) >> 10) + px0;
                    i64 y = ((ry * cs - rx * sn + 512) >> 10) + py0;
                    if x < 0 || y < 0 || x >= s^.w || y >= s^.h { continue; }
                    if s^.alpha(z, x, y) == 0 { continue; }
                    i64 c = pix_shade(s^.rgba(z, x, y), pct);
                    i64 bx = sp.ox + rx * scale;
                    i64 by = sp.oy + ry * scale - z * s^.layer * scale;
                    for qy = 0 < scale; qy++ { for qx = 0 < scale; qx++ { sp.f.set(bx + qx, by + qy, c); } }
                }
            }
        }
        return sp;
    }
}

// ---- HD-2D (step H0): the look of pixel art in a lit scene with depth: soft light, glow, a blurred distance, dark corners. Effects work on a Frame (the dots are 0xRRGGBBAA; the
// alpha is not changed; draw on an opaque background first: `Fx::background`). Whole numbers only, so every machine makes the same picture.
struct Fx {
    // every dot that is empty becomes `rgb` (0xRRGGBB) and opaque
    static void background(Frame^ f, i64 rgb) {
        for i = 0 < f^.px.len; i++ { if (f^.px[i] & 255) == 0 { f^.px[i] = (rgb << 8) | 255; } }
    }
    // the colour of every dot multiplied by pct / 100 (more than 100 brightens, clamped)
    static void scale(Frame^ f, i64 pct) {
        for i = 0 < f^.px.len; i++ { f^.px[i] = pix_shade(f^.px[i], pct); }
    }
    // a box blur: every dot becomes the average of the (2r+1) x (2r+1) dots around it (the border repeats its own dots); alpha is kept
    static void blur(Frame^ f, i64 r) {
        if r < 1 { return; }
        i64 w = f^.w;
        i64 h = f^.h;
        i64[] tmp = arr(w * h + 1);
        for i = 0 < (w * h); i++ { tmp.push(0); }
        i64 n = 2 * r + 1;
        for y = 0 < h; y++ {                                                   // horizontal
            for x = 0 < w; x++ {
                i64 sr = 0; i64 sg = 0; i64 sb = 0;
                for k = (0 - r) < (r + 1); k++ {
                    i64 xx = x + k;
                    if xx < 0 { xx = 0; }
                    if xx >= w { xx = w - 1; }
                    i64 c = f^.px[y * w + xx];
                    sr += (c >> 24) & 255; sg += (c >> 16) & 255; sb += (c >> 8) & 255;
                }
                tmp[y * w + x] = ((sr / n) << 24) | ((sg / n) << 16) | ((sb / n) << 8) | (f^.px[y * w + x] & 255);
            }
        }
        for y = 0 < h; y++ {                                                   // vertical
            for x = 0 < w; x++ {
                i64 sr = 0; i64 sg = 0; i64 sb = 0;
                for k = (0 - r) < (r + 1); k++ {
                    i64 yy = y + k;
                    if yy < 0 { yy = 0; }
                    if yy >= h { yy = h - 1; }
                    i64 c = tmp[yy * w + x];
                    sr += (c >> 24) & 255; sg += (c >> 16) & 255; sb += (c >> 8) & 255;
                }
                f^.px[y * w + x] = ((sr / n) << 24) | ((sg / n) << 16) | ((sb / n) << 8) | (f^.px[y * w + x] & 255);
            }
        }
        tmp.free();
    }
    // glow: the dots that are brighter than `threshold` (0..255, by 30% red + 59% green + 11% blue) are blurred with radius r and added, pct percent, to the picture
    static void bloom(Frame^ f, i64 threshold, i64 r, i64 pct) {
        Frame g = Frame::make(f^.w, f^.h);
        for i = 0 < f^.px.len; i++ {
            i64 c = f^.px[i];
            i64 lum = (((c >> 24) & 255) * 30 + ((c >> 16) & 255) * 59 + ((c >> 8) & 255) * 11) / 100;
            if lum >= threshold { g.px[i] = c | 255; } else { g.px[i] = 255; }
        }
        Fx::blur(@g, r);
        for i = 0 < f^.px.len; i++ {
            i64 c = f^.px[i];
            i64 b = g.px[i];
            i64 rr = ((c >> 24) & 255) + (((b >> 24) & 255) * pct) / 100;
            i64 gg = ((c >> 16) & 255) + (((b >> 16) & 255) * pct) / 100;
            i64 bb = ((c >> 8) & 255) + (((b >> 8) & 255) * pct) / 100;
            if rr > 255 { rr = 255; }
            if gg > 255 { gg = 255; }
            if bb > 255 { bb = 255; }
            f^.px[i] = (rr << 24) | (gg << 16) | (bb << 8) | (c & 255);
        }
        g.free();
    }
    // a point of light: the colour `rgb` (0xRRGGBB) added to the dots within `radius` of (x, y), strength pct percent in the middle and nothing at the radius (a straight fall)
    static void light(Frame^ f, i64 x, i64 y, i64 radius, i64 rgb, i64 pct) {
        if radius < 1 { return; }
        for yy = (y - radius) < (y + radius + 1); yy++ {
            for xx = (x - radius) < (x + radius + 1); xx++ {
                if xx < 0 || yy < 0 || xx >= f^.w || yy >= f^.h { continue; }
                i64 dx = xx - x;
                i64 dy = yy - y;
                i64 d2 = dx * dx + dy * dy;
                if d2 >= radius * radius { continue; }
                i64 d = 0;
                while d * d < d2 { d += 1; }
                i64 k = (radius - d) * pct / radius;                          // 0 .. pct
                i64 c = f^.px[yy * f^.w + xx];
                i64 rr = ((c >> 24) & 255) + (((rgb >> 16) & 255) * k) / 100;
                i64 gg = ((c >> 16) & 255) + (((rgb >> 8) & 255) * k) / 100;
                i64 bb = ((c >> 8) & 255) + ((rgb & 255) * k) / 100;
                if rr > 255 { rr = 255; }
                if gg > 255 { gg = 255; }
                if bb > 255 { bb = 255; }
                f^.px[yy * f^.w + xx] = (rr << 24) | (gg << 16) | (bb << 8) | (c & 255);
            }
        }
    }
    // dark corners: the picture is darkened by up to `pct` percent at the corners (by the square of the distance from the middle: nothing in the middle)
    static void vignette(Frame^ f, i64 pct) {
        i64 cx2 = f^.w - 1;                                               // twice the middle
        i64 cy2 = f^.h - 1;
        i64 dmax = cx2 * cx2 + cy2 * cy2;
        if dmax < 1 { return; }
        for y = 0 < f^.h; y++ {
            for x = 0 < f^.w; x++ {
                i64 dx = 2 * x - cx2;
                i64 dy = 2 * y - cy2;
                i64 k = 100 - pct * (dx * dx + dy * dy) / dmax;
                f^.px[y * f^.w + x] = pix_shade(f^.px[y * f^.w + x], k);
            }
        }
    }
    // a blurred distance: the rows within `band` rows of `focus_y` stay sharp; farther rows get more of the blurred picture (blur radius r), all of it after `ramp` more rows
    static void tilt_shift(Frame^ f, i64 focus_y, i64 band, i64 ramp, i64 r) {
        if ramp < 1 { ramp = 1; }
        Frame b = Frame::make(f^.w, f^.h);
        for i = 0 < f^.px.len; i++ { b.px[i] = f^.px[i]; }
        Fx::blur(@b, r);
        for y = 0 < f^.h; y++ {
            i64 d = y - focus_y;
            if d < 0 { d = 0 - d; }
            i64 wgt = 0;
            if d > band { wgt = (d - band) * 100 / ramp; }
            if wgt > 100 { wgt = 100; }
            if wgt == 0 { continue; }
            for x = 0 < f^.w; x++ {
                i64 c = f^.px[y * f^.w + x];
                i64 o = b.px[y * f^.w + x];
                i64 rr = (((c >> 24) & 255) * (100 - wgt) + ((o >> 24) & 255) * wgt) / 100;
                i64 gg = (((c >> 16) & 255) * (100 - wgt) + ((o >> 16) & 255) * wgt) / 100;
                i64 bb = (((c >> 8) & 255) * (100 - wgt) + ((o >> 8) & 255) * wgt) / 100;
                f^.px[y * f^.w + x] = (rr << 24) | (gg << 16) | (bb << 8) | (c & 255);
            }
        }
        b.free();
    }
    // a soft shadow under an object: an ellipse (rx, ry) centred at (x, y) that darkens the dots by pct percent in the middle and nothing at the edge
    static void shadow(Frame^ f, i64 x, i64 y, i64 rx, i64 ry, i64 pct) {
        if rx < 1 || ry < 1 { return; }
        for yy = (y - ry) < (y + ry + 1); yy++ {
            for xx = (x - rx) < (x + rx + 1); xx++ {
                if xx < 0 || yy < 0 || xx >= f^.w || yy >= f^.h { continue; }
                i64 dx = xx - x;
                i64 dy = yy - y;
                i64 q = (dx * dx * 100) / (rx * rx) + (dy * dy * 100) / (ry * ry);      // 0 in the middle, 100 on the edge of the ellipse
                if q >= 100 { continue; }
                i64 k = 100 - pct * (100 - q) / 100;
                f^.px[yy * f^.w + xx] = pix_shade(f^.px[yy * f^.w + xx], k);
            }
        }
    }
    // the look of HD-2D in one call: a little glow, a blurred distance (the focus in the middle row), dark corners
    static void hd2d(Frame^ f) {
        Fx::bloom(f, 190, 3, 45);
        Fx::tilt_shift(f, f^.h / 2, f^.h / 6, f^.h / 4, 2);
        Fx::vignette(f, 38);
    }
}

// the readers (outside Stack: a Result<Stack, Error> cannot be made inside the struct it holds)
struct Pix2d {
    // the stack from the dots of a PNG picture: n slices side by side, each (width / n) wide
    static Result<Stack, Error> from_png_strip(String data, i64 n, i64 layer) {
        bool ok = false;
        Image im = Png::decode(data, @ok);
        if !ok { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: the picture is not a PNG that can be read")); }
        if n < 1 || im.w % n != 0 { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: the width of the strip is not a whole number of slices")); }
        Stack s;
        s.w = im.w / n;
        s.h = im.h;
        s.n = n;
        s.layer = layer;
        s.px = "";
        for z = 0 < n; z++ {
            for y = 0 < s.h; y++ {
                for x = 0 < s.w; x++ {
                    s.px.push((char)im.red(z * s.w + x, y));
                    s.px.push((char)im.green(z * s.w + x, y));
                    s.px.push((char)im.blue(z * s.w + x, y));
                    s.px.push((char)im.alpha(z * s.w + x, y));
                }
            }
        }
        return Result<Stack, Error>::Ok(s);
    }

    // the stack from a MagicaVoxel file (.vox, version 150 or 200): the model of the first SIZE / XYZI chunks; a voxel (x, y, z) becomes the dot (x, size_y - 1 - y) of the slice z
    // (the model stands on its z = 0 layer; the front of MagicaVoxel, y = 0, is the bottom of the picture); the colours come from the RGBA chunk (when the file has none, the dots are
    // shades of grey by the colour index: the default palette of MagicaVoxel is not built in); the transforms of a scene (nTRN, nGRP, nSHP, models after the first) are not read.
    static Result<Stack, Error> from_vox(String d) {
        if d.len < 20 || d[0] != 'V' || d[1] != 'O' || d[2] != 'X' || d[3] != ' ' { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: this is not a .vox file (it must start with VOX )")); }
        i64 at = 8;
        i64 sx = 0; i64 sy = 0; i64 sz = 0;
        i64 nvox = 0; i64 vat = 0;
        i64[] pal = arr(260);
        bool have_pal = false;
        bool have_size = false;
        bool have_xyzi = false;
        while at + 12 <= d.len {
            String tag = d.slice(at, at + 4) + "";
            i64 n = pix_le32(d, at + 4);
            i64 kids = pix_le32(d, at + 8);
            i64 body = at + 12;
            if tag == "MAIN" { at = body; continue; }                      // the children follow at once
            if body + n > d.len { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: the .vox file is cut short")); }
            if tag == "SIZE" && !have_size { sx = pix_le32(d, body); sy = pix_le32(d, body + 4); sz = pix_le32(d, body + 8); have_size = true; }
            if tag == "XYZI" && have_size && !have_xyzi { nvox = pix_le32(d, body); vat = body + 4; have_xyzi = true; if vat + nvox * 4 > d.len { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: the voxels are cut short")); } }
            if tag == "RGBA" && n >= 1024 {
                for q = 0 < 256; q++ { pal.push(((d[body + q * 4] & 255) << 24) | ((d[body + q * 4 + 1] & 255) << 16) | ((d[body + q * 4 + 2] & 255) << 8) | 255); }
                have_pal = true;
            }
            at = body + n + kids;
        }
        if !have_size || !have_xyzi { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: the .vox file has no SIZE and XYZI chunk")); }
        if sx < 1 || sy < 1 || sz < 1 || sx * sy * sz > 4000000 { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: the size of the model is not usable")); }
        i64[] col = arr(256);                                           // colour index 1..255 of the voxel -> 0xRRGGBBAA
        for q = 0 < 256; q++ {
            if have_pal { col.push(pal[q]); } else { i64 g = (q * 255) / 255; col.push((g << 24) | (g << 16) | (g << 8) | 255); }
        }
        String px = "";
        i64 total = sx * sy * sz;
        for q = 0 < total * 4; q++ { px.push((char)0); }
        for v = 0 < nvox; v++ {
            i64 x = d[vat + v * 4] & 255;
            i64 y = d[vat + v * 4 + 1] & 255;
            i64 z = d[vat + v * 4 + 2] & 255;
            i64 ci = d[vat + v * 4 + 3] & 255;
            if x >= sx || y >= sy || z >= sz || ci == 0 { continue; }
            // the palette entry of the index i is the entry i - 1 of the RGBA chunk
            i64 c = col[ci - 1];
            i64 o = ((z * sy + (sy - 1 - y)) * sx + x) * 4;
            px[o] = (char)((c >> 24) & 255);
            px[o + 1] = (char)((c >> 16) & 255);
            px[o + 2] = (char)((c >> 8) & 255);
            px[o + 3] = (char)255;
        }
        Stack st;
        st.w = sx;
        st.h = sy;
        st.n = sz;
        st.layer = 1;
        st.px = px;
        return Result<Stack, Error>::Ok(st);
    }

    // the stack from the text of an .ascii file
    static Result<Stack, Error> from_ascii(String text) {
        String[] lines = text.split("\n");
        i64 w = 0;
        i64 h = 0;
        i64 n = 0;
        i64 layer = 1;
        i64[] pal_ch = arr(8);               // the characters of the palette
        i64[] pal_col = arr(8);              // their colours 0xRRGGBBAA
        Stack s;
        s.px = "";
        bool header = false;
        bool in_pal = false;
        bool have_size = false;
        i64 slice = 0 - 1;                   // the slice being read
        i64 row = 0;                         // the next line of the slice
        i64 ln = 0;
        while ln < lines.len {
            String raw = lines[ln] + "";
            ln += 1;
            String l = raw + "";
            if slice < 0 {
                // a note: a line that starts with #, or the end of a line after two blanks and a #  (a colour  r = #d03030  has one blank)
                i64 hash = l.find("  #");
                if hash >= 0 { l = l.slice(0, hash) + ""; }
            }
            String t = l.trim() + "";
            if slice < 0 && t.starts_with("#") { continue; }
            if slice >= 0 && row < h {
                // a line of the picture: exactly w characters (blanks count)
                if l.len == 0 && raw.len == 0 { continue; }
                if l.len != w { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: line " + stg(ln) + ": a line of a slice has " + stg(l.len) + " characters, " + stg(w) + " were expected")); }
                for x = 0 < w; x++ {
                    i64 k = 0 - 1;
                    for q = 0 < pal_ch.len; q++ { if pal_ch[q] == l[x] { k = q; } }
                    if k < 0 { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: line " + stg(ln) + " column " + stg(x + 1) + ": the character '" + l.slice(x, x + 1) + "' is not in the palette")); }
                    i64 c = pal_col[k];
                    s.px.push((char)((c >> 24) & 255));
                    s.px.push((char)((c >> 16) & 255));
                    s.px.push((char)((c >> 8) & 255));
                    s.px.push((char)(c & 255));
                }
                row += 1;
                continue;
            }
            if t.len == 0 { continue; }
            if !header {
                if t != "pix2d-ascii 1" { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: line " + stg(ln) + ": the first line must be  pix2d-ascii 1")); }
                header = true;
                continue;
            }
            if in_pal {
                if t == "end" { in_pal = false; continue; }
                // "r = #d03030"  or  ". = transparent"
                i64 eq = t.find("=");
                if eq < 1 { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: line " + stg(ln) + ": a palette line is  CHARACTER = #rrggbb  or  CHARACTER = transparent")); }
                String ch = t.slice(0, eq).trim() + "";
                String val = t.slice(eq + 1, t.len).trim() + "";
                if ch.len != 1 { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: line " + stg(ln) + ": the left side of a palette line is one character")); }
                i64 col = 0;
                if val != "transparent" {
                    if val.len != 7 || val[0] != '#' { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: line " + stg(ln) + ": a colour is #rrggbb")); }
                    for q = 1 < 7; q++ {
                        i64 d = val[q];
                        i64 v = 0 - 1;
                        if d >= '0' && d <= '9' { v = d - '0'; }
                        if d >= 'a' && d <= 'f' { v = d - 'a' + 10; }
                        if d >= 'A' && d <= 'F' { v = d - 'A' + 10; }
                        if v < 0 { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: line " + stg(ln) + ": a colour is #rrggbb")); }
                        col = col * 16 + v;
                    }
                    col = (col << 8) | 255;
                }
                pal_ch.push(ch[0]);
                pal_col.push(col);
                continue;
            }
            if t == "palette" { in_pal = true; continue; }
            if t.starts_with("size ") {
                String[] p = t.slice(5, t.len).split(" ");
                if p.len != 3 { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: line " + stg(ln) + ": size W H N")); }
                w = p[0].to_int();
                h = p[1].to_int();
                n = p[2].to_int();
                if w < 1 || h < 1 || n < 1 || w * h * n > 4000000 { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: line " + stg(ln) + ": the size is not usable")); }
                have_size = true;
                continue;
            }
            if t.starts_with("height ") { layer = t.slice(7, t.len).to_int(); continue; }
            if t.starts_with("slice ") {
                if !have_size { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: line " + stg(ln) + ": the line  size W H N  comes before the first slice")); }
                if slice >= 0 && row < h { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: line " + stg(ln) + ": the slice " + stg(slice) + " has " + stg(row) + " lines, " + stg(h) + " were expected")); }
                i64 want = t.slice(6, t.len).to_int();
                if want != slice + 1 { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: line " + stg(ln) + ": the slices are numbered 0, 1, 2 ... in order")); }
                slice = want;
                row = 0;
                continue;
            }
            return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: line " + stg(ln) + ": not understood: " + t));
        }
        if !header || !have_size { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: the file has no header or no size")); }
        if slice + 1 != n || row != h { return Result<Stack, Error>::Err(Error::make(ErrorKind::Invalid, "pix2d: the file has " + stg(slice + 1) + " slices (the last with " + stg(row) + " lines), size says " + stg(n) + " slices of " + stg(h) + " lines")); }
        s.w = w;
        s.h = h;
        s.n = n;
        s.layer = layer;
        return Result<Stack, Error>::Ok(s);
    }
}
