// airc dnssec DOMAIN and airc ipv6 HOST: two checks that are made of the questions of `airc dns` (dns.j): the server is the one of the system or @SERVER.
// dnssec: is the zone signed (DNSKEY there) and does the parent hold its DS? (a check that they are THERE: the signatures are not verified here.)
// ipv6: has the name an AAAA record? (the sockets of airc are IPv4: whether the address can be reached is not tried here.)

// the texts of the answers of one question (type 1 A, 28 AAAA, 43 DS, 48 DNSKEY ...); [] when the server did not answer; the first word of the list is "rcode N"
String[] dns_texts(String server, String name, i64 qtype, i64 secs) {
    String[] out = arr(4);
    String r = ask(server, 53, build_query(name, qtype, 4343), secs);
    if r.len < 12 { return out; }
    i64 rcode = (r[3] & 255) & 15;
    out.push("rcode " + stg(rcode));
    i64 qd = u16at(r, 4);
    i64 an = u16at(r, 6);
    i64[] e = arr(1);
    e.push(0);
    i64 p = 12;
    for k in 0..qd { name_at(r, p, e); p = e[0] + 4; }
    for k in 0..an {
        name_at(r, p, e);
        p = e[0];
        i64 type = u16at(r, p);
        i64 rdlen = u16at(r, p + 8);
        p += 10;
        if type == qtype { out.push(rdata_text(r, type, p, rdlen) + ""); }
        p += rdlen;
    }
    return out;
}

String checks_server(String[] a, i64 from) {
    for i in from..a.len { String x = a[i] + ""; if x.starts_with("@") { return x.slice(1, x.len) + ""; } }
    return Net::dns_server() + "";
}

i64 cmd_dnssec(String[] a) {
    String name = "";
    for i in 1..a.len { String x = a[i] + ""; if x.starts_with("-") { jerr << "airc dnssec: DOMAIN [@SERVER]\n"; return 2; } if !x.starts_with("@") && name.len == 0 { name = x + ""; } }
    if name.len == 0 { jerr << "airc dnssec: DOMAIN [@SERVER]   (is the zone signed, and does the parent hold its DS?)\n"; return 2; }
    String server = checks_server(a, 1);
    i64[] so = octets_of(server);
    if so.len != 4 { jerr << "airc dnssec: no name server found (use @8.8.8.8)\n"; return 1; }
    String[] keys = dns_texts(server, name, 48, 3);
    String[] ds = dns_texts(server, name, 43, 3);
    if keys.len == 0 && ds.len == 0 { jerr << "airc dnssec: no answer from " << server << "\n"; return 1; }
    i64 nk = keys.len - 1;
    i64 nd = ds.len - 1;
    if nk < 0 { nk = 0; }
    if nd < 0 { nd = 0; }
    jout << name << ": DNSKEY records " << nk << ", DS records " << nd << "\n";
    if nk > 0 && nd > 0 { jout << "dnssec: the zone is signed and the parent holds its DS (the signatures are not verified here)\n"; return 0; }
    if nk > 0 { jout << "dnssec: the zone has keys but the parent has no DS: the chain is not closed, a resolver will not validate it\n"; return 1; }
    if nd > 0 { jout << "dnssec: the parent holds a DS but the zone gives no DNSKEY: a resolver that validates will refuse the name\n"; return 1; }
    jout << "dnssec: the zone is not signed\n";
    return 1;
}

i64 cmd_ipv6(String[] a) {
    String name = "";
    for i in 1..a.len { String x = a[i] + ""; if x.starts_with("-") { jerr << "airc ipv6: HOST [@SERVER]\n"; return 2; } if !x.starts_with("@") && name.len == 0 { name = x + ""; } }
    if name.len == 0 { jerr << "airc ipv6: HOST [@SERVER]   (has the name an IPv6 address?)\n"; return 2; }
    String server = checks_server(a, 1);
    i64[] so = octets_of(server);
    if so.len != 4 { jerr << "airc ipv6: no name server found (use @8.8.8.8)\n"; return 1; }
    String[] v6 = dns_texts(server, name, 28, 3);
    String[] v4 = dns_texts(server, name, 1, 3);
    if v6.len == 0 && v4.len == 0 { jerr << "airc ipv6: no answer from " << server << "\n"; return 1; }
    i64 n6 = v6.len - 1;
    i64 n4 = v4.len - 1;
    if n6 < 0 { n6 = 0; }
    if n4 < 0 { n4 = 0; }
    for i in 1..v6.len { jout << name << "  AAAA  " << v6[i] << "\n"; }
    for i in 1..v4.len { jout << name << "  A     " << v4[i] << "\n"; }
    if n6 > 0 { jout << "ipv6: " << name << " has " << n6 << " IPv6 address(es) (and " << n4 << " IPv4); whether they can be reached is not tried (the sockets of airc are IPv4)\n"; return 0; }
    jout << "ipv6: " << name << " has no IPv6 address";
    if n4 > 0 { jout << " (only IPv4: " << n4 << ")"; }
    jout << "\n";
    return 1;
}
