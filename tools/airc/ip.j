// airc ip: the addresses of this machine (so that ifconfig / ip need not be installed). Made from tools/jbox/jbox.jex (do_ip): Android closes netlink and /proc/net,
// an ioctl on a socket still works. Routes: only where /proc/net/route can be read (not on Android).

String ip_ipv4(char^ b, i64 off) {
    return stg(((i64)b[off]) & 255) + "." + stg(((i64)b[off + 1]) & 255) + "." + stg(((i64)b[off + 2]) & 255) + "." + stg(((i64)b[off + 3]) & 255);
}

String ip_hex2(i64 v) {
    String d = "0123456789abcdef";
    String r = "";
    r.push(d[(v >> 4) & 15]);
    r.push(d[v & 15]);
    return r;
}

i64 ip_prefix(char^ b, i64 off) {
    i64 n = 0;
    for i in 0..4 {
        i64 v = ((i64)b[off + i]) & 255;
        while v > 0 { n += v & 1; v = v >> 1; }
    }
    return n;
}

i64 cmd_ip(String[] a) {
    String what = "addr";
    if a.len > 1 { what = a[1]; }
    if what == "a" || what == "address" { what = "addr"; }
    if what == "l" { what = "link"; }
    if what == "r" || what == "neigh" || what == "n" || what == "rule" || what == "tunnel" { what = "route"; }
    if what == "route" {
        jerr << "airc ip: Android does not allow an app to read or change routes and neighbours (that needs root)\n";
        return 1;
    }
    if what != "addr" && what != "link" { jerr << "airc ip: only `ip addr` and `ip link` are possible here (Android closes netlink)\n"; return 1; }
    i64 s = Sys::socket_udp();                  // socket(AF_INET, SOCK_DGRAM)
    if s < 0 { { jerr << "airc ip: cannot open a socket\n"; return 1; } }
    char r[64];
    i64 shown = 0;
    for idx in 1..128 {
        Mem::set(@r, 0, 64);
        r[16] = (char)(idx & 255);
        r[17] = (char)((idx >> 8) & 255);
        if Sys::ioctl(s, NET_IF_NAME, @r) < 0 { continue; }      // SIOCGIFNAME: the name of interface number idx
        String name = "";
        for i in 0..16 { if r[i] == 0 { break; } name.push(r[i]); }
        char q[64];
        Mem::set(@q, 0, 64);
        for i in 0..16 { q[i] = r[i]; }
        String flags = "";
        i64 mtu = 0;
        i64 up = 0;
        i64 fl = 0;
        if Sys::ioctl(s, NET_IF_FLAGS, @q) >= 0 { fl = (((i64)q[16]) & 255) | ((((i64)q[17]) & 255) << 8); }       // SIOCGIFFLAGS
        if (fl & 1) != 0 { flags = flags + "UP,"; up = 1; }
        if (fl & 8) != 0 { flags = flags + "LOOPBACK,"; }
        if (fl & 2) != 0 { flags = flags + "BROADCAST,"; }
        if (fl & 0x40) != 0 { flags = flags + "RUNNING,"; }
        if (fl & 0x1000) != 0 { flags = flags + "MULTICAST,"; }
        if flags.len > 0 { flags.pop(); }
        Mem::set(@q, 0, 64);
        for i in 0..16 { q[i] = r[i]; }
        if Sys::ioctl(s, NET_IF_MTU, @q) >= 0 { mtu = (((i64)q[16]) & 255) | ((((i64)q[17]) & 255) << 8) | ((((i64)q[18]) & 255) << 16); }     // SIOCGIFMTU
        String mac = "";
        Mem::set(@q, 0, 64);
        for i in 0..16 { q[i] = r[i]; }
        if Sys::ioctl(s, NET_IF_MAC, @q) >= 0 {                                                                      // SIOCGIFHWADDR
            i64 any = 0;
            for i in 0..6 { if q[18 + i] != 0 { any = 1; } }
            if any == 1 { for i in 0..6 { if i > 0 { mac = mac + ":"; } mac = mac + ip_hex2(((i64)q[18 + i]) & 255); } }
        }
        String ip4 = "";
        i64 pre = 0;
        Mem::set(@q, 0, 64);
        for i in 0..16 { q[i] = r[i]; }
        if Sys::ioctl(s, NET_IF_ADDR, @q) >= 0 && q[16] == 2 {                                                         // SIOCGIFADDR
            ip4 = ip_ipv4(@q, 20);
            char m[64];
            Mem::set(@m, 0, 64);
            for i in 0..16 { m[i] = r[i]; }
            if Sys::ioctl(s, NET_IF_MASK, @m) >= 0 { pre = ip_prefix(@m, 20); }                                       // SIOCGIFNETMASK
        }
        String state = "DOWN";
        if up == 1 { state = "UP"; }
        jout << idx << ": " << name << ": <" << flags << "> mtu " << mtu << " state " << state << "\n";
        if mac.len > 0 { jout << "    link/ether " << mac << "\n"; }
        if what == "addr" && ip4.len > 0 { jout << "    inet " << ip4 << "/" << pre << "\n"; }
        shown += 1;
    }
    Sys::close(s);
    if shown == 0 { { jerr << "airc ip: no interface could be read\n"; return 1; } }
    return 0;
}


// airc route: the routes of this machine, from /proc/net/route (Linux). Android closes it: then the answer says so.
i64 cmd_route(String[] a) {
    Result<String, Error> r = Fs::read_text("/proc/net/route");
    switch r {
        Result::Ok(t): {
            String[] ls = t.split("\n");
            jout << "destination      gateway          interface  metric\n";
            for i in 1..ls.len {
                String[] f = ls[i].split("\t");
                if f.len < 8 { continue; }
                jout << hex_ip(f[1] + "") << "  " << hex_ip(f[2] + "") << "  " << f[0] << "  " << f[6] << "\n";
            }
            return 0;
        }
        Result::Err(e): {
            jerr << "airc route: this system does not let a program read the routes (Android closes /proc/net/route; it needs root)\n";
            return 1;
        }
    }
    return 1;
}

// "0100A8C0" (little endian hex of /proc/net/route) as 192.168.0.1
String hex_ip(String h) {
    if h.len != 8 { return h; }
    String d = "0123456789ABCDEF";
    String out = "";
    for k in 0..4 {
        i64 at = 6 - 2 * k;
        i64 hi = 0;
        i64 lo = 0;
        for q in 0..16 { if d[q] == h[at] { hi = q; } if d[q] == h[at + 1] { lo = q; } }
        if k > 0 { out = out + "."; }
        out = out + stg(hi * 16 + lo);
    }
    return out;
}
