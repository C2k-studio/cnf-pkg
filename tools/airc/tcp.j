// airc tcp: the work of `nc` inside airc (so that nc need not be installed): connect, listen (-l), test (-z, with a range of ports), -v, -w.
// Made from tools/nc/nc.jex; the two copies are kept alike by hand (the tests of both check the same things).
bool is_address(String s) {
    String[] p = s.split(".");
    if p.len != 4 { return false; }
    for k in 0..4 { i64 v = whole_of(p[k] + "", 0 - 1); if v < 0 || v > 255 { return false; } }
    return true;
}

i64 put(i64 fd, char^ buf, i64 n) {
    i64 done = 0;
    while done < n {
        i64 k = Sys::write(fd, buf + done, n - done);
        if k <= 0 { return k; }
        done += k;
    }
    return done;
}

// the two ways of the data: the keyboard (or a pipe) to the connection, the connection to the screen; ms: the longest silence (0: no limit)
i64 relay(i64 sock, i64 ms) {
    char buf[4096];
    char pfd[16];
    i64^ q = (i64^)@pfd;
    bool open_in = true;
    while true {
        i64 fd0 = 4294967295;
        if open_in { fd0 = 0; }
        q[0] = fd0 | (1 << 32);
        q[1] = sock | (1 << 32);
        i64 wait = 0 - 1;
        char ts[16];
        i64^ t = (i64^)@ts;
        i64 tp = 0;
        if ms > 0 { t[0] = ms / 1000; t[1] = (ms % 1000) * 1000000; tp = (i64)@ts; }
        i64 r = Sys::ppoll(@pfd, 2, tp);
        if r < 0 { continue; }
        if r == 0 { return 0; }                                                       // silence for too long
        i64 rev0 = (q[0] >> 48) & 65535;
        i64 rev1 = (q[1] >> 48) & 65535;
        if (rev1 & 25) != 0 && (rev1 & 1) == 0 { return 0; }
        if (rev1 & 1) != 0 {
            i64 n = Sys::read(sock, @buf, 4096);
            if n <= 0 { return 0; }
            put(1, @buf, n);
        }
        if open_in && (rev0 & 17) != 0 {
            i64 n = Sys::read(0, @buf, 4096);
            if n <= 0 { open_in = false; Sys::shutdown(sock, 1); }     // no more to send: tell the other side
            else { if put(sock, @buf, n) <= 0 { return 1; } }
        }
    }
    return 0;
}

void tcp_help() {
    jout << "airc tcp: talk over a TCP connection\n\n";
    jout << "USAGE\n  airc tcp [FLAGS] HOST PORT\n  airc tcp -l PORT\n\n";
    jout << "ARGUMENTS\n  HOST   a name or an address (a name is looked up)\n  PORT   a number from 1 to 65535\n\n";
    jout << "FLAGS\n  -l          wait for one connection\n  -z          only test: open or not (exit 0 or 1)\n  -w SEC      leave after SEC seconds without data\n  -v          say what happens (listening, connected, closed ports)\n";
    jout << "  -h, --help  this page   -V, --version  the version\n\n";
    jout << "EXAMPLES\n  airc tcp example.org 80\n  airc tcp -z 127.0.0.1 8080\n  airc tcp -z example.org 20-30\n  airc tcp -l 9000\n\n";
    jout << "Ctrl-D (or the end of a pipe) ends what you send; the other side ends the rest.\n";
}

i64 cmd_tcp(String[] a) {
    bool listen = false;
    bool zero = false;
    bool verbose = false;
    i64 wsec = 0;
    String[] ops = arr(4);
    i64 i = 1;
    while i < a.len {
        String x = a[i] + "";
        bool combined = false;                                              // -zv: letters together
        if x.len > 2 && x.starts_with("-") && !x.starts_with("--") {
            String rest_letters = x.slice(1, x.len) + "";
            String left_over = rest_letters.replace("l", "").replace("z", "").replace("v", "") + "";
            combined = left_over.len == 0;
        }
        if x == "--help" || x == "-h" { tcp_help(); return 0; }
        else if x == "-l" { listen = true; }
        else if x == "-z" { zero = true; }
        else if x == "-v" { verbose = true; }
        else if x == "-w" && i + 1 < a.len { i += 1; wsec = whole_of(a[i] + "", 0); }
        else if combined {
            String letters = x.slice(1, x.len) + "";                          // -zv, -lv: letters together, as the real nc takes them
            if letters.contains("l") { listen = true; }
            if letters.contains("z") { zero = true; }
            if letters.contains("v") { verbose = true; }
        }
        else if x.starts_with("-") && x.len > 1 { wrong_option("airc", x + "", "-l -z -v -w --help --version"); return 2; }
        else { ops.push(x + ""); }
        i += 1;
    }
    if listen {
        if ops.len != 1 { jerr << "airc tcp: nc -l PORT\n"; return 2; }
        i64 port = whole_of(ops[0] + "", 0 - 1);
        if port < 1 || port > 65535 { jerr << "airc tcp: bad port\n"; return 2; }
        i64 l = 0;
        switch Net::tcp_listen(port) {
            Result::Ok(fd): { l = fd; }
            Result::Err(e): { jerr << "airc tcp: cannot listen on " << port << ": " << e.message << "\n"; return 1; }
        }
        i64 c = 0;
        bool got = false;
        if verbose { jerr << "airc tcp: listening on port " << port << "\n"; }
        Busy::start("waiting for a connection on " + stg(port));
        switch Net::accept(l) {
            Result::Ok(fd): { c = fd; got = true; }
            Result::Err(e): { }
        }
        Busy::done();
        if !got { jerr << "airc tcp: nothing connected\n"; return 1; }
        if verbose { jerr << "airc tcp: a connection came in\n"; }
        i64 rc = relay(c, wsec * 1000);
        Net::close(c);
        Net::close(l);
        return rc;
    }
    if ops.len != 2 { jerr << "airc tcp: nc HOST PORT   (see nc --help)\n"; return 2; }
    String host = ops[0] + "";
    String ps = ops[1] + "";
    if zero && ps.contains("-") {                                             // nc -z HOST 20-30: which of the ports answer (the ports that are open are written)
        String[] ends = ps.split("-");
        i64 p1 = whole_of(ends[0] + "", 0 - 1);
        i64 p2 = whole_of(ends[1] + "", 0 - 1);
        if ends.len != 2 || p1 < 1 || p2 > 65535 || p1 > p2 || p2 - p1 > 1023 { jerr << "airc tcp: a range like 20-30 (at most 1024 ports)\n"; return 2; }
        String rip = host;
        if !is_address(host) {
            switch Net::dns_try_lookup(host) {
                Result::Ok(ra): { rip = ra; }
                Result::Err(re): { jerr << "airc tcp: the name " << host << " was not found\n"; return 1; }
            }
        }
        i64 open_count = 0;
        for rp in p1..p2 + 1 {
            switch Net::tcp_connect(rip, rp) {
                Result::Ok(rfd): { Net::close(rfd); open_count += 1; jout << host << " " << rp << " open\n"; }
                Result::Err(re2): { if verbose { jerr << "airc tcp: " << host << " " << rp << " closed\n"; } }
            }
        }
        if open_count == 0 { return 1; }
        return 0;
    }
    i64 port = whole_of(ps, 0 - 1);
    if port < 1 || port > 65535 { jerr << "airc tcp: bad port\n"; return 2; }
    String ip = host;
    String dns_failed = "";
    String conn_failed = "";
    i64 s = 0;
    Busy::start("connecting to " + host + " " + stg(port));            // library busy: a spinner on a terminal while the name and the connection are waited for
    if !is_address(host) {
        switch Net::dns_try_lookup(host) {
            Result::Ok(a): { ip = a; }
            Result::Err(e): { dns_failed = "nc: the name " + host + " was not found\n"; }
        }
        if dns_failed.len == 0 && !is_address(ip) { dns_failed = "nc: the name " + host + " was not found\n"; }
    }
    if dns_failed.len == 0 {
        switch Net::tcp_connect(ip, port) {
            Result::Ok(fd): { s = fd; }
            Result::Err(e): { conn_failed = "nc: cannot connect to " + host + " " + stg(port) + ": " + e.message + "\n"; }
        }
    }
    Busy::done();
    if dns_failed.len > 0 { jerr << dns_failed; return 1; }
    if conn_failed.len > 0 { if !zero { jerr << conn_failed; } return 1; }
    if verbose { jerr << "airc tcp: connected to " << host << " (" << ip << ") port " << port << "\n"; }
    if zero { Net::close(s); jout << host << " " << port << " open\n"; return 0; }
    i64 rc = relay(s, wsec * 1000);
    Net::close(s);
    return rc;
}
