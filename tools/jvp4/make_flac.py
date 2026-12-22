#!/usr/bin/env python3
# make_flac.py OUT.flac [KIND]: a small FLAC encoder written from the FLAC format (RFC 9639) for the tests of flac.j. It uses every kind of subframe and stereo mode
# so that the decoder is tried on all of them. The MD5 in STREAMINFO is made here, with hashlib, from the samples: nothing of the decoder is used.
# KIND: stereo16 (default) | mono8 | mono24 | wasted
import sys, struct, hashlib, random, math

class Bits:
    def __init__(self): self.v = 0; self.n = 0
    def put(self, value, n):
        if n == 0: return
        self.v = (self.v << n) | (value & ((1 << n) - 1)); self.n += n
    def signed(self, value, n): self.put(value & ((1 << n) - 1), n)
    def unary(self, q): self.put(0, q); self.put(1, 1)
    def align(self):
        while self.n % 8: self.put(0, 1)
    def bytes(self):
        assert self.n % 8 == 0
        return self.v.to_bytes(self.n // 8, 'big') if self.n else b''

def crc8(b):
    c = 0
    for x in b:
        c ^= x
        for _ in range(8): c = ((c << 1) ^ 0x07) & 0xFF if c & 0x80 else (c << 1) & 0xFF
    return c

def crc16(b):
    c = 0
    for x in b:
        c ^= x << 8
        for _ in range(8): c = ((c << 1) ^ 0x8005) & 0xFFFF if c & 0x8000 else (c << 1) & 0xFFFF
    return c

def utf8_num(n):
    if n < 0x80: return bytes([n])
    out = []; first_max = 0x3F
    k = 0
    while n >> (6 * (k + 1)) >= (0x40 >> (k + 1)) and k < 6: k += 1
    # general form of UTF-8 for numbers up to 36 bits
    for length in range(2, 8):
        if n < (1 << (5 * length + 1 - (0 if length > 1 else 0)) if False else 1 << ({2: 11, 3: 16, 4: 21, 5: 26, 6: 31, 7: 36}[length])):
            bs = []
            m = n
            for _ in range(length - 1): bs.append(0x80 | (m & 0x3F)); m >>= 6
            lead = ((0xFF << (8 - length)) & 0xFF) | m
            return bytes([lead] + bs[::-1])
    raise ValueError

def rice_write(bw, res, order, total, method=0):
    # one partition order that fits; the best parameter for each partition
    porder = 0
    while (total >> (porder + 1)) > order and (total % (1 << (porder + 1))) == 0 and porder < 4: porder += 1
    parts = 1 << porder
    bw.put(method, 2); bw.put(porder, 4)
    at = 0
    pbits = 4 if method == 0 else 5
    for p in range(parts):
        n = (total >> porder) - (order if p == 0 else 0)
        part = res[at:at + n]; at += n
        zz = [(2 * r if r >= 0 else -2 * r - 1) for r in part]
        best = None
        for k in range(0, (1 << pbits) - 1):
            cost = sum((z >> k) + 1 + k for z in zz)
            if best is None or cost < best[0]: best = (cost, k)
        k = best[1]
        bw.put(k, pbits)
        for z in zz: bw.unary(z >> k); bw.put(z & ((1 << k) - 1), k)

def subframe(bw, x, bps, kind, wasted=0):
    n = len(x)
    bw.put(0, 1)
    if kind == 'const':
        bw.put(0, 6); bw.put(1 if wasted else 0, 1)
        if wasted: bw.unary(wasted - 1)
        bw.signed(x[0] >> wasted, bps - wasted)
        return
    if kind == 'verbatim':
        bw.put(1, 6); bw.put(1 if wasted else 0, 1)
        if wasted: bw.unary(wasted - 1)
        for v in x: bw.signed(v >> wasted, bps - wasted)
        return
    xs = [v >> wasted for v in x]; b = bps - wasted
    if kind.startswith('fixed'):
        order = int(kind[5:]); bw.put(8 + order, 6); bw.put(1 if wasted else 0, 1)
        if wasted: bw.unary(wasted - 1)
        for v in xs[:order]: bw.signed(v, b)
        res = []
        for i in range(order, n):
            if order == 0: p = 0
            elif order == 1: p = xs[i-1]
            elif order == 2: p = 2*xs[i-1] - xs[i-2]
            elif order == 3: p = 3*xs[i-1] - 3*xs[i-2] + xs[i-3]
            else: p = 4*xs[i-1] - 6*xs[i-2] + 4*xs[i-3] - xs[i-4]
            res.append(xs[i] - p)
        rice_write(bw, res, order, n)
        return
    if kind.startswith('lpc'):
        order = int(kind[3:]); bw.put(32 + order - 1, 6); bw.put(1 if wasted else 0, 1)
        if wasted: bw.unary(wasted - 1)
        for v in xs[:order]: bw.signed(v, b)
        prec = 8; shift = 4
        coef = [round((16 * 0.9 ** j) * (1 if j % 2 == 0 else -0.5)) for j in range(order)]
        bw.put(prec - 1, 4); bw.signed(shift, 5)
        for c in coef: bw.signed(c, prec)
        res = []
        for i in range(order, n):
            p = sum(coef[j] * xs[i - 1 - j] for j in range(order)) >> shift
            res.append(xs[i] - p)
        rice_write(bw, res, order, n, method=1 if order > 2 else 0)
        return
    raise ValueError(kind)

def frame(num, chans, bps, rate, mode, kinds, wasted=0):
    n = len(chans[0])
    bsz = {192: 1, 576: 2, 1152: 3, 2304: 4, 4608: 5, 256: 8, 512: 9, 1024: 10, 2048: 11, 4096: 12, 8192: 13}
    if n in bsz: bscode = bsz[n]; tail = b''
    else: bscode = 7; tail = struct.pack('>H', n - 1)
    szcode = {8: 1, 12: 2, 16: 4, 20: 5, 24: 6}[bps]
    chcode = {'ind': len(chans) - 1, 'left_side': 8, 'side_right': 9, 'mid_side': 10}[mode]
    hdr = Bits(); hdr.put(0x3FFE, 14); hdr.put(0, 1); hdr.put(0, 1); hdr.put(bscode, 4); hdr.put(0, 4); hdr.put(chcode, 4); hdr.put(szcode, 3); hdr.put(0, 1)
    h = hdr.bytes() + utf8_num(num) + tail
    h += bytes([crc8(h)])
    bw = Bits()
    if mode == 'left_side': L, R = chans; subs = [L, [l - r for l, r in zip(L, R)]]; widths = [bps, bps + 1]
    elif mode == 'side_right': L, R = chans; subs = [[l - r for l, r in zip(L, R)], R]; widths = [bps + 1, bps]
    elif mode == 'mid_side': L, R = chans; subs = [[(l + r) >> 1 for l, r in zip(L, R)], [l - r for l, r in zip(L, R)]]; widths = [bps, bps + 1]
    else: subs = chans; widths = [bps] * len(chans)
    for x, w, k in zip(subs, widths, kinds): subframe(bw, x, w, k, wasted)
    bw.align()
    body = h + bw.bytes()
    return body + struct.pack('>H', crc16(body))

def build(kind):
    rnd = random.Random(7)
    if kind == 'stereo16':
        rate, bps, nch, total, bs = 44100, 16, 2, 9000, 2048
    elif kind == 'mono8': rate, bps, nch, total, bs = 8000, 8, 1, 3000, 1024
    elif kind == 'mono24': rate, bps, nch, total, bs = 96000, 24, 1, 5000, 1152
    elif kind == 'wasted': rate, bps, nch, total, bs = 22050, 16, 2, 4096, 1024
    lim = (1 << (bps - 1)) - 1
    def tone(f, amp): return [int(max(-lim - 1, min(lim, amp * lim * math.sin(2 * math.pi * f * i / rate) + rnd.randint(-40, 40)))) for i in range(total)]
    chans = [tone(440, 0.6), tone(659, 0.5)][:nch]
    if kind == 'wasted': chans = [[(v >> 2) << 2 for v in c] for c in chans]
    wasted = 2 if kind == 'wasted' else 0
    frames = b''; num = 0
    plan = {'stereo16': [('ind', ['fixed2', 'lpc4']), ('left_side', ['verbatim', 'fixed1']), ('side_right', ['lpc2', 'fixed3']), ('mid_side', ['fixed4', 'fixed0']), ('ind', ['const', 'const'])],
            'mono8': [('ind', ['fixed2']), ('ind', ['lpc8']), ('ind', ['verbatim'])],
            'mono24': [('ind', ['lpc3']), ('ind', ['fixed1']), ('ind', ['fixed2']), ('ind', ['verbatim'])],
            'wasted': [('ind', ['fixed2', 'lpc2']), ('ind', ['fixed1', 'verbatim']), ('ind', ['fixed2', 'fixed2']), ('ind', ['lpc4', 'fixed3'])]}[kind]
    at = 0; i = 0
    while at < total:
        n = min(bs, total - at)
        part = [c[at:at + n] for c in chans]
        mode, kinds = plan[i % len(plan)]
        if kinds[0] == 'const': part = [[c[0]] * n for c in part]; chans_replace = True
        if kinds[0] == 'const':
            for ci in range(nch): chans[ci][at:at + n] = part[ci]
        frames += frame(num, part, bps, rate, mode, kinds[:nch] if nch == len(kinds) else kinds[:nch], wasted)
        at += n; num += 1; i += 1
    nbytes = (bps + 7) // 8
    pcm = b''.join(b''.join((chans[c][j] & ((1 << (8 * nbytes)) - 1)).to_bytes(nbytes, 'little') for c in range(nch)) for j in range(total))
    md5 = hashlib.md5(pcm).digest()
    si = struct.pack('>HHIIII', bs, bs, 0, 0, 0, 0)[:8]            # min/max block size (2+2), min/max frame size (3+3) below
    si = struct.pack('>HH', bs, bs) + (0).to_bytes(3, 'big') + (0).to_bytes(3, 'big')
    packed = (rate << 44) | ((nch - 1) << 41) | ((bps - 1) << 36) | total
    si += packed.to_bytes(8, 'big') + md5
    out = b'fLaC' + bytes([0x80]) + len(si).to_bytes(3, 'big') + si + frames
    return out, pcm, rate, nch, bps

if __name__ == '__main__':
    kind = sys.argv[2] if len(sys.argv) > 2 else 'stereo16'
    data, pcm, rate, nch, bps = build(kind)
    open(sys.argv[1], 'wb').write(data)
    open(sys.argv[1] + '.pcm', 'wb').write(pcm)
    print(kind, rate, nch, bps, len(pcm))
