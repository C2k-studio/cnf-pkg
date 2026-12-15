// airc dns: the work of `dig` inside airc (so that dig need not be installed). Made from tools/dig/dig.jex; the two copies are kept alike by hand.
i64 type_code(String t) {
    String u = t.upper();
    if u == "A" { return 1; }
    if u == "NS" { return 2; }
    if u == "CNAME" { return 5; }
    if u == "SOA" { return 6; }
    if u == "PTR" { return 12; }
    if u == "MX" { return 15; }
    if u == "TXT" { return 16; }
    if u == "AAAA" { return 28; }
    if u == "ANY" { return 255; }
    return 0 - 1;
}

String type_name(i64 c) {
    if c == 1 { return "A"; }
    if c == 2 { return "NS"; }
    if c == 5 { return "CNAME"; }
    if c == 6 { return "SOA"; }
    if c == 12 { return "PTR"; }
    if c == 15 { return "MX"; }
    if c == 16 { return "TXT"; }
    if c == 28 { return "AAAA"; }
    return "TYPE" + stg(c);
}

// the question: header, the name in labels, the type, the class IN
String build_query(String name, i64 qtype, i64 id) {
    String q = "";
    q.push((char)((id >> 8) & 255)); q.push((char)(id & 255));
    q.push((char)1); q.push((char)0);                          // flags: recursion desired
    q.push((char)0); q.push((char)1);                          // one question
    for i in 0..6 { q.push((char)0); }                         // no answers, authorities, additionals
    String[] labels = name.split(".");
    for i in 0..labels.len {
        String l = labels[i] + "";
        if l.len == 0 { continue; }
        q.push((char)l.len);
        for k in 0..l.len { q.push(l[k]); }
    }
    q.push((char)0);
    q.push((char)((qtype >> 8) & 255)); q.push((char)(qtype & 255));
    q.push((char)0); q.push((char)1);
    return q;
}

i64 u16at(String r, i64 at) { return ((r[at] & 255) << 8) | (r[at + 1] & 255); }
i64 u32at(String r, i64 at) { return ((r[at] & 255) << 24) | ((r[at + 1] & 255) << 16) | ((r[at + 2] & 255) << 8) | (r[at + 3] & 255); }

// the name that starts at `at` (labels, or a pointer to earlier labels); the position after it comes back in end[0]
String name_at(String r, i64 at, i64[] end) {
    String out = "";
    i64 p = at;
    bool jumped = false;
    i64 after = 0;
    i64 guard = 0;
    while p < r.len && guard < 100 {
        guard += 1;
        i64 len = r[p] & 255;
        if len == 0 { p += 1; break; }
        if (len & 192) == 192 {
            i64 target = ((len & 63) << 8) | (r[p + 1] & 255);
            if !jumped { after = p + 2; }
            jumped = true;
            p = target;
            continue;
        }
        p += 1;
        for k in 0..len { out.push(r[p + k]); }
        out = out + ".";
        p += len;
    }
    if !jumped { after = p; }
    end[0] = after;
    if out.len == 0 { out = "."; }
    return out;
}

String ip4_text(String r, i64 at) { return stg(r[at] & 255) + "." + stg(r[at + 1] & 255) + "." + stg(r[at + 2] & 255) + "." + stg(r[at + 3] & 255); }

String ip6_text(String r, i64 at) {
    String h = "0123456789abcdef";
    String out = "";
    for g in 0..8 {
        i64 v = u16at(r, at + g * 2);
        String part = "";
        part = part + h.slice((v >> 12) & 15, ((v >> 12) & 15) + 1) + h.slice((v >> 8) & 15, ((v >> 8) & 15) + 1) + h.slice((v >> 4) & 15, ((v >> 4) & 15) + 1) + h.slice(v & 15, (v & 15) + 1);
        while part.len > 1 && part[0] == '0' { part = part.slice(1, part.len); }
        if g > 0 { out = out + ":"; }
        out = out + part;
    }
    return out;
}

// the text of the data of a record
String rdata_text(String r, i64 type, i64 at, i64 len) {
    i64[] e = arr(1);
    e.push(0);
    if type == 1 && len == 4 { return ip4_text(r, at); }
    if type == 28 && len == 16 { return ip6_text(r, at); }
    if type == 2 || type == 5 || type == 12 { return name_at(r, at, e); }
    if type == 15 { String ex = name_at(r, at + 2, e); return stg(u16at(r, at)) + " " + ex; }
    if type == 16 {
        String t = "";
        i64 p = at;
        while p < at + len { i64 l = r[p] & 255; p += 1; for k in 0..l { t.push(r[p + k]); } p += l; }
        return "\"" + t + "\"";
    }
    if type == 6 {
        String m = name_at(r, at, e);
        i64 p = e[0];
        String rn = name_at(r, p, e);
        p = e[0];
        return m + " " + rn + " " + stg(u32at(r, p)) + " " + stg(u32at(r, p + 4)) + " " + stg(u32at(r, p + 8)) + " " + stg(u32at(r, p + 12)) + " " + stg(u32at(r, p + 16));
    }
    return "(" + stg(len) + " bytes)";
}

// one question to one server by UDP; the answer message, or an empty String
String ask(String server, i64 port, String query, i64 secs) {
    i64[] o = octets_of(server);
    if o.len != 4 { return ""; }
    i64 fd = Sys::socket_udp();                  // socket(AF_INET, SOCK_DGRAM)
    if fd < 0 { return ""; }
    char sa[16];
    Net::make_addr(@sa, o[0], o[1], o[2], o[3], port);
    i64 sent = Sys::sendto(fd, query.c(), query.len, 0, @sa, 16);
    if sent < 0 { Sys::close(fd); return ""; }
    char pfd[8];
    i64^ q = (i64^)@pfd;
    q[0] = fd | (1 << 32);
    char ts[16];
    i64^ t = (i64^)@ts;
    t[0] = secs; t[1] = 0;
    i64 r = Sys::ppoll(@pfd, 1, @ts);
    String got = "";
    if r > 0 {
        char buf[4096];
        i64 n = Sys::recvfrom(fd, @buf, 4096, 0, null, null);
        for k in 0..n { got.push(buf[k]); }
    }
    Sys::close(fd);
    return got;
}

void dns_help() {
    jout << "airc dns: ask a name server about a name\n\n";
    jout << "USAGE\n  airc dns [FLAGS] NAME [TYPE] [@SERVER]\n  airc dns -x ADDRESS\n\n";
    jout << "ARGUMENTS\n  NAME     the name to look up\n  TYPE     A (default) AAAA MX NS TXT CNAME SOA PTR ANY\n  @SERVER  ask this server (an IP)\n\n";
    jout << "FLAGS\n  +short      only the answers\n  -x ADDRESS  the name of an address\n  -t SEC      wait SEC seconds (3)\n  -p PORT     the port of the server (53)\n";
    jout << "  -h, --help  this page   -V, --version  the version\n\n";
    jout << "EXAMPLES\n  airc dns example.org\n  airc dns example.org MX @8.8.8.8\n  airc dns +short example.org\n  airc dns -x 8.8.8.8\n";
}

i64 cmd_dns(String[] a) {
    String name = "";
    String tname = "A";
    String server = "";
    bool short_out = false;
    bool reverse = false;
    i64 secs = 3;
    i64 port = 53;
    i64 i = 1;
    while i < a.len {
        String x = a[i] + "";
        if x == "--help" || x == "-h" { dns_help(); return 0; }
        else if x == "+short" { short_out = true; }
        else if x == "-x" { reverse = true; }
        else if x == "-p" && i + 1 < a.len { i += 1; port = whole_of(a[i] + "", 0); if port < 1 || port > 65535 { jerr << "airc dns: -p PORT\n"; return 2; } }
        else if x == "-t" && i + 1 < a.len { i += 1; secs = whole_of(a[i] + "", 0); if secs < 1 { jerr << "airc dns: -t SEC\n"; return 2; } }
        else if x.starts_with("@") { server = x.slice(1, x.len); }
        else if x.starts_with("-") && x.len > 1 { wrong_option("airc", x + "", "-x -t -p --help --version"); return 2; }
        else if name.len == 0 { name = x + ""; }
        else { tname = x + ""; }
        i += 1;
    }
    if name.len == 0 { dns_help(); return 2; }
    if reverse {
        i64[] ro = octets_of(name);
        if ro.len != 4 { jerr << "airc dns: -x wants an address like 8.8.8.8\n"; return 2; }
        name = stg(ro[3]) + "." + stg(ro[2]) + "." + stg(ro[1]) + "." + stg(ro[0]) + ".in-addr.arpa";
        tname = "PTR";
    }
    i64 qtype = type_code(tname);
    if qtype < 0 { jerr << "airc dns: unknown type " << tname << "\n"; return 2; }
    if server.len == 0 { server = Net::dns_server(); }
    i64[] server_octets = octets_of(server);
    if server_octets.len != 4 { jerr << "airc dns: no name server found (use @8.8.8.8)\n"; return 1; }
    String query = build_query(name, qtype, 4242);
    Busy::start("asking " + server + " for " + name);                 // a spinner while the server answers (library busy; a terminal only)
    String r = ask(server, port, query, secs);
    Busy::done();
    if r.len < 12 { jerr << "airc dns: no answer from " << server << "\n"; return 1; }
    i64 rcode = (r[3] & 255) & 15;
    i64 qd = u16at(r, 4);
    i64 an = u16at(r, 6);
    i64 ns = u16at(r, 8);
    i64[] e = arr(1);
    e.push(0);
    i64 p = 12;
    for k in 0..qd { name_at(r, p, e); p = e[0] + 4; }
    if !short_out {
        String why = "no error";
        if rcode == 3 { why = "NXDOMAIN (the name does not exist)"; } else if rcode == 2 { why = "SERVFAIL (the server failed)"; } else if rcode == 5 { why = "REFUSED"; } else if rcode != 0 { why = "error " + stg(rcode); }
        jout << ";; server " << server << "   status: " << why << "   answers: " << an << "\n";
        jout << ";; QUESTION: " << name << " " << type_name(qtype) << "\n";
        if an > 0 { jout << ";; ANSWER:\n"; }
    }
    for k in 0..(an + ns) {
        String owner = name_at(r, p, e);
        p = e[0];
        i64 type = u16at(r, p);
        i64 ttl = u32at(r, p + 4);
        i64 rdlen = u16at(r, p + 8);
        p += 10;
        String text = rdata_text(r, type, p, rdlen);
        if k == an && !short_out { jout << ";; AUTHORITY:\n"; }
        if short_out { if k < an { jout << text << "\n"; } }
        else { jout << owner << "  " << ttl << "  IN  " << type_name(type) << "  " << text << "\n"; }
        p += rdlen;
    }
    if rcode != 0 { return 1; }
    return 0;
}
