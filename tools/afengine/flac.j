// flac.j: a FLAC decoder made of Jex only (RFC 9639 / the FLAC format: metadata blocks, frames, subframes constant, verbatim, fixed and LPC, Rice residual, the three stereo modes).
// It makes the samples as bytes (signed, little-endian, ceil(bits / 8) bytes each, channels interleaved) - the form that the MD5 of STREAMINFO is made over, so a decoded file checks itself.
// The CRC-8 of every frame header and the CRC-16 of every frame are checked too.

String f_d;                 // the file
i64 f_bit;                  // the position in bits
i64 f_end;                  // the size in bits
bool f_bad;                 // a read went past the end

// n bits (0 to 32) as an unsigned number
i64 fbits(i64 n) {
    i64 v = 0;
    i64 left = n;
    while left > 0 {
        i64 byte = f_bit >> 3;
        if byte >= f_d.len { f_bad = true; return 0; }
        i64 have = 8 - (f_bit & 7);
        i64 take = left;
        if take > have { take = have; }
        i64 cur = (f_d[byte] & 255) >> (have - take);
        v = (v << take) | (cur & ((1 << take) - 1));
        f_bit += take;
        left -= take;
    }
    return v;
}

// n bits as a signed (two's complement) number
i64 fsigned(i64 n) {
    if n == 0 { return 0; }
    i64 v = fbits(n);
    if (v >> (n - 1)) != 0 { v = v - (1 << n); }
    return v;
}

// zeros up to the next 1 (the 1 is read too): the number of zeros
i64 funary() {
    i64 n = 0;
    while true {
        i64 byte = f_bit >> 3;
        if byte >= f_d.len { f_bad = true; return 0; }
        i64 b = (f_d[byte] & 255) << (f_bit & 7) & 255;                   // the bits that are left in this byte, at the top
        if b == 0 { n += 8 - (f_bit & 7); f_bit += 8 - (f_bit & 7); continue; }
        while (b & 128) == 0 { b = (b << 1) & 255; n += 1; f_bit += 1; }
        f_bit += 1;
        return n;
    }
    return n;
}

i64 crc8_of(String d, i64 from, i64 to) {
    i64 c = 0;
    for i in from..to {
        c = c xor (d[i] & 255);
        for k in 0..8 { if (c & 128) != 0 { c = ((c << 1) xor 7) & 255; } else { c = (c << 1) & 255; } }
    }
    return c;
}

i64 crc16_of(String d, i64 from, i64 to) {
    i64 c = 0;
    for i in from..to {
        c = c xor ((d[i] & 255) << 8);
        for k in 0..8 { if (c & 32768) != 0 { c = ((c << 1) xor 32773) & 65535; } else { c = (c << 1) & 65535; } }
    }
    return c;
}

// the UTF-8 like number of a frame header (1 to 7 bytes); -1 when it is not one
i64 futf8() {
    i64 first = fbits(8);
    if (first & 128) == 0 { return first; }
    i64 more = 0;
    i64 mask = 64;
    while (first & mask) != 0 && more < 6 { more += 1; mask = mask >> 1; }
    if more == 0 { return 0 - 1; }
    i64 v = first & (mask - 1);
    for i in 0..more { i64 b = fbits(8); if (b & 192) != 128 { return 0 - 1; } v = (v << 6) | (b & 63); }
    return v;
}

// the residual of one subframe: n values into `out` from `start` (the predictor order is `order`)
i64[] g_s;                  // the samples of the channels of one frame: channel c from c * 65536
i64 g_base;                 // where the channel that is read now begins

bool fresidual(i64 start, i64 total, i64 order) {
    i64 method = fbits(2);
    if method > 1 { return false; }
    i64 porder = fbits(4);
    i64 parts = 1 << porder;
    if (total >> porder) < order { return false; }
    i64 bits = 4;
    i64 escape = 15;
    if method == 1 { bits = 5; escape = 31; }
    i64 at = start;
    for p in 0..parts {
        i64 n = total >> porder;
        if p == 0 { n = n - order; }
        i64 param = fbits(bits);
        if param == escape {
            i64 raw = fbits(5);
            for k in 0..n { g_s[g_base + at] = fsigned(raw); at += 1; }
        } else {
            for k in 0..n {
                i64 q = funary();
                i64 v = (q << param) | fbits(param);
                g_s[g_base + at] = (v >> 1) xor (0 - (v & 1));
                at += 1;
            }
        }
        if f_bad { return false; }
    }
    return true;
}

// one subframe: `n` samples of `bps` bits into g_s[g_base + 0..n]
bool fsubframe(i64 n, i64 bps) {
    if fbits(1) != 0 { return false; }
    i64 type = fbits(6);
    i64 wasted = 0;
    if fbits(1) == 1 { wasted = funary() + 1; }
    i64 b = bps - wasted;
    if b < 1 { return false; }
    if type == 0 {
        i64 v = fsigned(b);
        for i in 0..n { g_s[g_base + i] = v; }
    } else if type == 1 {
        for i in 0..n { g_s[g_base + i] = fsigned(b); }
    } else if type >= 8 && type <= 12 {
        i64 order = type - 8;
        for i in 0..order { g_s[g_base + i] = fsigned(b); }
        if !fresidual(order, n, order) { return false; }
        for i in order..n {
            i64 r = g_s[g_base + i];
            if order == 0 { g_s[g_base + i] = r; }
            else if order == 1 { g_s[g_base + i] = r + g_s[g_base + (i - 1)]; }
            else if order == 2 { g_s[g_base + i] = r + 2 * g_s[g_base + (i - 1)] - g_s[g_base + (i - 2)]; }
            else if order == 3 { g_s[g_base + i] = r + 3 * g_s[g_base + (i - 1)] - 3 * g_s[g_base + (i - 2)] + g_s[g_base + (i - 3)]; }
            else { g_s[g_base + i] = r + 4 * g_s[g_base + (i - 1)] - 6 * g_s[g_base + (i - 2)] + 4 * g_s[g_base + (i - 3)] - g_s[g_base + (i - 4)]; }
        }
    } else if type >= 32 {
        i64 order = type - 31;
        for i in 0..order { g_s[g_base + i] = fsigned(b); }
        i64 prec = fbits(4) + 1;
        if prec == 16 { return false; }
        i64 shift = fsigned(5);
        if shift < 0 { return false; }
        i64[] coef = arr(order);
        for i in 0..order { coef.push(fsigned(prec)); }
        if !fresidual(order, n, order) { return false; }
        for i in order..n {
            i64 sum = 0;
            for j in 0..order { sum += coef[j] * g_s[g_base + (i - 1 - j)]; }
            g_s[g_base + i] = g_s[g_base + i] + (sum >> shift);
        }
    } else { return false; }
    if wasted > 0 { for i in 0..n { g_s[g_base + i] = g_s[g_base + i] << wasted; } }
    return !f_bad;
}

// the result of a decode: the text that says what was found, or a text that starts with "!" and says what is wrong
String g_flac_pcm;
i64 g_flac_rate;
i64 g_flac_channels;
i64 g_flac_bps;
i64 g_flac_total;
String g_flac_md5;           // 32 hex letters, "" when the file did not carry one (all zero)

String flac_decode(String data) {
    f_d = data; f_bit = 0; f_bad = false;
    g_flac_pcm = ""; g_flac_md5 = "";
    String magic = "";
    if data.len >= 4 { magic = data.slice(0, 4) + ""; }
    if data.len < 42 || magic != "fLaC" { return "!this is not a FLAC file"; }
    f_bit = 32;
    bool last = false;
    bool info = false;
    while !last {
        i64 lastbit = fbits(1);
        last = lastbit == 1;
        i64 btype = fbits(7);
        i64 blen = fbits(24);
        i64 start = f_bit >> 3;
        if f_bad || start + blen > data.len { return "!a metadata block is cut"; }
        if btype == 0 {
            if blen < 34 { return "!STREAMINFO is too short"; }
            f_bit += 32;                                                  // the two block sizes
            f_bit += 48;                                                  // the two frame sizes
            g_flac_rate = fbits(20);
            g_flac_channels = fbits(3) + 1;
            g_flac_bps = fbits(5) + 1;
            g_flac_total = (fbits(4) << 32) | fbits(32);
            String h = "";
            bool zero = true;
            String hexd = "0123456789abcdef";
            for i in 0..16 { i64 x = fbits(8); if x != 0 { zero = false; } h = h + hexd.slice(x >> 4, (x >> 4) + 1) + hexd.slice(x & 15, (x & 15) + 1); }
            if !zero { g_flac_md5 = h; }
            info = true;
        }
        f_bit = (start + blen) * 8;
    }
    if !info { return "!no STREAMINFO"; }
    if g_flac_bps > 24 || g_flac_bps < 4 { return "!" + stg(g_flac_bps) + " bits per sample is not supported"; }
    i64 bytes = (g_flac_bps + 7) / 8;
    i64 nch = g_flac_channels;
    g_s = arr(nch * 65536);
    for i in 0..nch * 65536 { g_s.push(0); }
    i64 frame = 0;
    String pcm = "";
    i64 done = 0;
    while (f_bit >> 3) + 4 < data.len {
        i64 fstart = f_bit >> 3;
        if fbits(14) != 16382 { return "!frame " + stg(frame) + ": no sync code"; }
        fbits(1);
        fbits(1);
        i64 bscode = fbits(4);
        i64 rcode = fbits(4);
        i64 chcode = fbits(4);
        i64 szcode = fbits(3);
        fbits(1);
        i64 num = futf8();
        if num < 0 { return "!frame " + stg(frame) + ": a bad frame number"; }
        i64 bs = 0;
        if bscode == 1 { bs = 192; } else if bscode >= 2 && bscode <= 5 { bs = 576 << (bscode - 2); }
        else if bscode == 6 { bs = fbits(8) + 1; } else if bscode == 7 { bs = fbits(16) + 1; }
        else if bscode >= 8 { bs = 256 << (bscode - 8); }
        if rcode == 12 { fbits(8); } else if rcode == 13 || rcode == 14 { fbits(16); }
        i64 hend = f_bit >> 3;
        i64 crc = fbits(8);
        if f_bad || bs < 1 || bs > 65535 { return "!frame " + stg(frame) + ": a bad header"; }
        if crc8_of(data, fstart, hend) != crc { return "!frame " + stg(frame) + ": the CRC-8 of the header is wrong"; }
        i64 bps = g_flac_bps;
        if szcode == 1 { bps = 8; } else if szcode == 2 { bps = 12; } else if szcode == 4 { bps = 16; } else if szcode == 5 { bps = 20; } else if szcode == 6 { bps = 24; }
        i64 nc = nch;
        if chcode <= 7 { nc = chcode + 1; } else if chcode <= 10 { nc = 2; } else { return "!frame " + stg(frame) + ": a reserved channel assignment"; }
        if nc != nch { return "!frame " + stg(frame) + ": the channels differ from STREAMINFO"; }
        for c in 0..nc {
            i64 sb = bps;
            if chcode == 8 && c == 1 { sb += 1; }
            if chcode == 9 && c == 0 { sb += 1; }
            if chcode == 10 && c == 1 { sb += 1; }
            g_base = c * 65536;
            if !fsubframe(bs, sb) { return "!frame " + stg(frame) + ": a bad subframe in channel " + stg(c); }
        }
        i64 aligned = (f_bit + 7) >> 3;
        f_bit = aligned * 8;
        i64 c16 = fbits(16);
        if f_bad { return "!frame " + stg(frame) + ": cut"; }
        if crc16_of(data, fstart, aligned) != c16 { return "!frame " + stg(frame) + ": the CRC-16 is wrong"; }
        if chcode == 8 { for i in 0..bs { g_s[1 * 65536 + i] = g_s[0 * 65536 + i] - g_s[1 * 65536 + i]; } }
        else if chcode == 9 { for i in 0..bs { g_s[0 * 65536 + i] = g_s[0 * 65536 + i] + g_s[1 * 65536 + i]; } }
        else if chcode == 10 {
            for i in 0..bs {
                i64 mid = g_s[0 * 65536 + i];
                i64 side = g_s[1 * 65536 + i];
                mid = (mid << 1) | (side & 1);
                g_s[0 * 65536 + i] = (mid + side) >> 1;
                g_s[1 * 65536 + i] = (mid - side) >> 1;
            }
        }
        for i in 0..bs {
            for c in 0..nc {
                i64 v = g_s[c * 65536 + i];
                for k in 0..bytes { pcm.push((char)((v >> (8 * k)) & 255)); }
            }
        }
        done += bs;
        frame += 1;
    }
    g_flac_pcm = pcm;
    if done != g_flac_total && g_flac_total != 0 { return "!the file has " + stg(done) + " samples, STREAMINFO says " + stg(g_flac_total); }
    g_flac_total = done;
    return "ok";
}

// the samples in the form of a WAV file: 8 bit is unsigned there (FLAC has it signed), and a sample of 12 or 20 bits is moved to the top of its bytes
String flac_wav_pcm(String pcm, i64 bps) {
    i64 bytes = (bps + 7) / 8;
    if bytes == 1 && bps == 8 {
        String r = "";
        for i in 0..pcm.len { r.push((char)(((pcm[i] & 255) + 128) & 255)); }
        return r;
    }
    if bps % 8 == 0 { return pcm; }
    i64 shift = 8 * bytes - bps;
    String r = "";
    i64 i = 0;
    while i + bytes <= pcm.len {
        i64 v = 0;
        for k in 0..bytes { v = v | ((pcm[i + k] & 255) << (8 * k)); }
        v = v << shift;
        for k in 0..bytes { r.push((char)((v >> (8 * k)) & 255)); }
        i += bytes;
    }
    return r;
}

// a WAV file (RIFF, PCM) around the samples
String flac_wav(String samples, i64 rate, i64 channels, i64 bps) {
    i64 bytes = (bps + 7) / 8;
    String pcm = flac_wav_pcm(samples, bps);
    String h = "RIFF";
    h = h + le32s(36 + pcm.len) + "WAVEfmt " + le32s(16) + le16s(1) + le16s(channels) + le32s(rate) + le32s(rate * channels * bytes) + le16s(channels * bytes) + le16s(bytes * 8) + "data" + le32s(pcm.len);
    return h + pcm;
}
String le16s(i64 v) { String r = ""; r.push((char)(v & 255)); r.push((char)((v >> 8) & 255)); return r; }
String le32s(i64 v) { String r = ""; r.push((char)(v & 255)); r.push((char)((v >> 8) & 255)); r.push((char)((v >> 16) & 255)); r.push((char)((v >> 24) & 255)); return r; }
