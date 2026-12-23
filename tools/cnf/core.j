// core.j: what ex and jc share: the HTTPS client (TLS 1.3), downloads with a progress bar and checks, tar, small helpers. (it was part of jget, now ex, downloads; jc installs the tools and the libraries with it.)


i64 g_quiet;                 // -q: no progress bar
i64 g_exec;                  // -x: make the downloaded file executable

// the error output (the language has no cerr yet)
void err(String m) {
    Sys::write(2, m.c(), m.len);
}

bool is_tty() {
    return Sys::isatty(2) == 0;
}

// a name is letters, digits and _ only: it becomes a file name, so no / and no ..
bool name_ok(String n) {
    if n.len == 0 || n.len > 60 { return false; }
    for i in 0..n.len {
        i64 c = n[i];
        bool good = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_';
        if !good { return false; }
    }
    return true;
}

// run a program and give its exit code (127: it was not found or could not start)
i64 run_prog(String cmd, String[] args) {
    switch Proc::run(cmd, args) {
        Result::Ok(code): return code;
        Result::Err(e): return 127;
    }
    return 127;
}

// the name of the file for an address: the last part of the path, without ? and #; index.html when there is none
String name_of(String url) {
    String u = url;
    i64 q = u.find("?");
    if q >= 0 { u = u.slice(0, q); }
    i64 h = u.find("#");
    if h >= 0 { u = u.slice(0, h); }
    i64 scheme = u.find("://");
    if scheme >= 0 { u = u.slice(scheme + 3, u.len); }
    i64 slash = u.find("/");
    if slash < 0 { return "index.html"; }
    String path = u.slice(slash, u.len);
    i64 last = 0;
    for i in 0..path.len {
        if path[i] == '/' { last = i + 1; }
    }
    String n = url_decode(path.slice(last, path.len));
    if n.len == 0 || n == "." || n == ".." { return "index.html"; }
    return n;
}

i64 hex_digit(i64 c) {
    if c >= '0' && c <= '9' { return c - '0'; }
    if c >= 'a' && c <= 'f' { return c - 'a' + 10; }
    if c >= 'A' && c <= 'F' { return c - 'A' + 10; }
    return -1;
}

// %20 -> a space, %E0%B8... -> the letters; a / or a zero byte in it becomes _ (the name stays one file name)
String url_decode(String s) {
    String r = "";
    i64 i = 0;
    while i < s.len {
        if s[i] == '%' && i + 2 < s.len && hex_digit(s[i + 1] & 255) >= 0 && hex_digit(s[i + 2] & 255) >= 0 {
            i64 c = hex_digit(s[i + 1] & 255) * 16 + hex_digit(s[i + 2] & 255);
            if c == '/' || c == 0 { c = '_'; }
            r.push((char)c);
            i += 3;
        } else { r.push(s[i]); i += 1; }
    }
    return r;
}

// move a finished file into place (a rename: the file is whole or it is not there)
bool put_in_place(String part, String to) {
    i64 r = Sys::rename(part.c(), to.c());
    if r < 0 {
        err("cnf: cannot write " + to + ": " + Error::reason(r) + "\n");
        Sys::unlink(part.c());
        return false;
    }
    return true;
}

// curl, or wget when there is no curl; the file is written to to.part and renamed when it is whole. false (with a message) when it cannot
bool download_external(String address, String to, bool quiet) {
    bool show = !quiet && is_tty() && to != "-";
    String target = to + ".part";
    String[] a = arr(0);
    a.push("-fL");
    if show { a.push("--progress-bar"); } else { a.push("-sS"); }
    if to != "-" {
        a.push("-o");
        a.push(target);
    }
    a.push(address);
    i64 code = run_prog("curl", a);
    if code == 127 {
        String[] w = arr(0);
        if !show { w.push("-q"); }
        w.push("-O");
        if to == "-" { w.push("-"); } else { w.push(target); }
        w.push(address);
        code = run_prog("wget", w);
        if code == 127 {
            err("cnf: neither curl nor wget was found; cnf fetches http:// and https:// addresses by itself, but this one failed and the other kinds of address need curl or wget: " + address + "\n");
            return false;
        }
    }
    if code != 0 {
        if to != "-" { Sys::unlink(target.c()); }
        err("cnf: cannot fetch " + address + " (exit code " + stg(code) + ")\n");
        return false;
    }
    if to == "-" { return true; }
    return put_in_place(target, to);
}

// a refusal because of the certificate or the proof of the key: curl would not be asked then (the answer is "no")
bool security_refusal(String why) {
    return why.contains("certificate") || why.contains("not trusted") || why.contains("did not prove");
}

// fetch one address; to = "-" writes it to the screen. false (with a message) when it cannot
bool g_mute;                  // while true, download_one keeps its error in g_last_err instead of printing it
String g_last_err;

// the name on the bar: the file of a tool in the making is  .NAME.new  (or .part): the bar says NAME
String download_label(String to) {
    i64 last = 0 - 1;
    for i in 0..to.len { if to[i] == '/' { last = i; } }
    String b = to.slice(last + 1, to.len);
    if b.starts_with(".") { b = b.slice(1, b.len); }
    if b.ends_with(".new") { b = b.slice(0, b.len - 4); }
    if b.ends_with(".part") { b = b.slice(0, b.len - 5); }
    return b;
}

bool download_one(String address, String to, bool quiet) {
    String native_err = "";
    String waiting = prefetched(address);                        // fetched already with the others (fetchmany.j)
    if waiting.len > 0 && Fs::exists(waiting) { if Fs::rename(waiting, to).is_ok() { return true; } }
    if address.starts_with("http://") || address.starts_with("https://") {
        if to == "-" {
            switch Net::http.try_get(address) {
                Result::Ok(body): { Sys::write(1, body.c(), body.len); return true; }
                Result::Err(e): { native_err = e.message; }
            }
        } else if !quiet && Sys::isatty(2) == 0 {
            // on a screen the bar is drawn by the library cgate (the language no longer has one): a child process downloads, this one draws the bar
            Cgate::label(download_label(to));
            Cgate::look("none");
            if Cgate::get(address, to, false) { return true; }
            return false;
        } else {
            i64 show = 0;
            switch Net::http.try_download(address, to, show) {
                Result::Ok(n): { return true; }
                Result::Err(e): { native_err = e.message; }
            }
        }
        // the server answered with an error (curl would get the same answer), or the certificate was refused
        if native_err.starts_with("HTTP ") || security_refusal(native_err) {
            if g_mute { g_last_err = native_err + ""; } else { err("cnf: " + native_err + "\n"); }
            return false;
        }
    }
    // other addresses (file://, ftp://), and a failure of the native client that curl or wget may do better (a server with an older TLS)
    if download_external(address, to, quiet) { return true; }
    if native_err.len > 0 { if g_mute { g_last_err = native_err + ""; } else { err("cnf: " + native_err + "\n"); } }
    return false;
}

// spec = one address, or several separated by | (the same file on several servers): the first that works
bool download(String spec, String to, bool quiet) {
    String[] list = spec.split("|");
    for i in 0..list.len {
        if list[i].trim().len > 0 {
            if download_one(list[i].trim(), to, quiet) { return true; }
        }
    }
    return false;
}

bool make_dir(String dir) {
    switch Dir::make_all(dir) {
        Result::Ok(x): return true;
        Result::Err(e): { err("cnf: cannot make the folder " + dir + ": " + e.message + "\n"); return false; }
    }
    return false;
}

// the path of this program
String self_path() {
    char buf[300];
    i64 n = Sys::readlink("/proc/self/exe", @buf, 290);
    String r = "";
    if n <= 0 { return r; }
    for i in 0..n { r.push(buf[i]); }
    return r;
}

String default_bin_dir() {
    switch Env::get("PREFIX") {
        Option::Some(p): { if p.len > 0 { return p + "/bin"; } }
        Option::None: { }
    }
    switch Env::get("HOME") {
        Option::Some(h): return h + "/.local/bin";
        Option::None: return "./bin";
    }
    return "./bin";
}

// copy the file `from` to `to` (to.new first, then renamed), with the permissions of an executable; any bytes
bool install_file(String from, String to) {
    i64 in = Sys::open_read(from.c());
    if in < 0 { err("cnf: cannot read " + from + ": " + Error::reason(in) + "\n"); return false; }
    String tmp = to + ".new";
    i64 out = Sys::open(tmp.c(), OPEN_WRITE | OPEN_CREATE | OPEN_TRUNC, MODE_DIR);
    if out < 0 {
        Sys::close(in);
        err("cnf: cannot write " + tmp + ": " + Error::reason(out) + "\n");
        return false;
    }
    char buf[8192];
    bool ok = true;
    while true {
        i64 n = Sys::read(in, @buf, 8192);
        if n < 0 { ok = false; break; }
        if n == 0 { break; }
        i64 off = 0;
        while off < n {
            i64 w = Sys::write(out, @buf + off, n - off);
            if w <= 0 { ok = false; break; }
            off += w;
        }
        if !ok { break; }
    }
    Sys::close(in);
    Sys::close(out);
    if !ok {
        Sys::unlink(tmp.c());
        err("cnf: cannot copy " + from + "\n");
        return false;
    }
    Sys::chmod(tmp.c(), MODE_DIR);
    return put_in_place(tmp, to);
}

// ---- tar files (no compression): the files that belong to a tool, such as the library of the compiler
bool read_exact(i64 fd, char^ buf, i64 n) {
    i64 got = 0;
    while got < n {
        i64 r = Sys::read(fd, buf + got, n - got);
        if r <= 0 { return false; }
        got += r;
    }
    return true;
}

i64 tar_number(char^ p, i64 len) {
    i64 v = 0;
    for i in 0..len {
        i64 c = p[i] & 255;
        if c >= '0' && c <= '7' { v = v * 8 + (c - '0'); } else if v > 0 { break; }
    }
    return v;
}

// puts the files of the tar into the folder dir; a name with .. or a name that starts with / is refused
// a tar that is packed with gzip (the files of a tool, a .tar.gz): unpacked next to itself first, then read as a tar
bool untar(String path, String dir) {
    i64 g = Sys::open_read(path.c());
    if g < 0 { err("cnf: cannot read " + path + "\n"); return false; }
    char magic[2];
    i64 got = Sys::read(g, @magic, 2);
    Sys::close(g);
    if got == 2 && (magic[0] & 255) == 31 && (magic[1] & 255) == 139 {
        Result<String, Error> rz = Fs::read_bytes(path);
        if !rz.is_ok() { err("cnf: cannot read " + path + "\n"); return false; }
        bool zok = false;
        String plain = Gzip::unpack(rz.take(), @zok);
        if !zok { err("cnf: the gzip file " + path + " is damaged\n"); return false; }
        String tmp = path + ".plain";
        if !Fs::write_bytes(tmp, plain).is_ok() { err("cnf: cannot write " + tmp + "\n"); return false; }
        plain = "";
        bool good = untar_plain(tmp, dir);
        Fs::remove(tmp);
        return good;
    }
    return untar_plain(path, dir);
}

#define BUILT_FOR "/data/data/com.jaric.app/files/"     // the folder the packages of cnf-pkg were built for: links and scripts are moved to the real one
String tar_names;                                                   // the names that untar_plain put in place, one per line (when tar_record)
bool tar_record;

// the records of a PAX header ("LENGTH KEY=VALUE\n"): the value of the key, "" when there is none. Python's tarfile and GNU tar write
// names that do not fit in 100 bytes (or are not ASCII) this way.
String pax_value(String data, String key) {
    i64 at = 0;
    while at < data.len {
        i64 n = 0;
        i64 k = at;
        while k < data.len && data[k] >= '0' && data[k] <= '9' { n = n * 10 + (data[k] - '0'); k += 1; }
        if n <= 0 || at + n > data.len || k >= data.len || data[k] != ' ' { break; }
        k += 1;
        i64 eq = k;
        while eq < at + n && data[eq] != '=' { eq += 1; }
        if eq < at + n {
            String found = data.slice(k, eq) + "";
            if found == key { return data.slice(eq + 1, at + n - 1) + ""; }
        }
        at += n;
    }
    return "";
}

// is a folder on the way to dir/name a link? (a tar that makes a link `l` and then a file `l/x` would write outside the folder: refused)
bool tar_through_link(String dir, String name) {
    String path = dir + "";
    String[] parts = name.split("/");
    char lb[8];
    for i in 0..parts.len {
        if i == parts.len - 1 { break; }                              // the last part is the entry itself
        if parts[i].len == 0 { continue; }
        path = path + "/" + parts[i];
        if Sys::readlink(path.c(), @lb, 8) >= 0 { return true; }
    }
    return false;
}

bool untar_plain(String path, String dir) {
    i64 fd = Sys::open_read(path.c());
    if fd < 0 { err("cnf: cannot read " + path + "\n"); return false; }
    char h[512];
    char blk[4096];
    bool ok = true;
    String longname = "";                                           // from a GNU long name entry (L) or a PAX header, used by the next entry
    String longlink = "";                                           // the same for the target of a link (K, PAX linkpath)
    while ok {
        if !read_exact(fd, @h, 512) { break; }
        if h[0] == 0 { break; }
        String name = "";
        for i in 0..100 { if h[i] != 0 { name.push(h[i]); } else { break; } }
        String prefix = "";
        if h[257] == 'u' && h[258] == 's' && h[259] == 't' {
            for i in 345..500 { if h[i] != 0 { prefix.push(h[i]); } else { break; } }
        }
        if prefix.len > 0 { name = prefix + "/" + name; }
        i64 size = tar_number(@h + 124, 12);
        i64 kind = h[156] & 255;
        if kind == 'L' || kind == 'K' || kind == 'x' || kind == 'g' {                              // GNU long name / long link target: the text is in the data
            String text = "";
            i64 tleft = size;
            while tleft > 0 && ok {
                i64 n = tleft;
                if n > 4096 { n = 4096; }
                if !read_exact(fd, @blk, n) { ok = false; break; }
                for i in 0..n { if blk[i] != 0 || kind == 'x' { text.push(blk[i]); } }
                tleft -= n;
            }
            i64 tpad = (512 - size % 512) % 512;
            if tpad > 0 && ok { if !read_exact(fd, @blk, tpad) { ok = false; } }
            if kind == 'L' { longname = text; }
            if kind == 'K' { longlink = text; }
            if kind == 'x' {
                String pn = pax_value(text + "", "path");
                if pn.len > 0 { longname = pn; }
                String pl = pax_value(text + "", "linkpath");
                if pl.len > 0 { longlink = pl; }
            }
            continue;
        }
        if longname.len > 0 { name = longname; longname = ""; }
        String mylink = longlink;
        longlink = "";
        bool bad = name.len == 0 || name[0] == '/';
        for i in 0..name.len { if name[i] == '.' && i + 1 < name.len && name[i + 1] == '.' { bad = true; } }
        if bad { err("cnf: a file name in the tar is not allowed: " + name + "\n"); ok = false; break; }
        if tar_through_link(dir, name) { err("cnf: a file name in the tar goes through a link: " + name + "\n"); ok = false; break; }
        String full = dir + "/" + name;
        if tar_record && kind != '5' { tar_names += name + "\n"; }
        if kind == '5' || name[name.len - 1] == '/' {
            if !make_dir(full) { ok = false; }
        } else if kind == '0' || kind == 0 {
            i64 slash = 0 - 1;
            for i in 0..full.len { if full[i] == '/' { slash = i; } }
            if slash > 0 { make_dir(full.slice(0, slash)); }
            Sys::unlink(full.c());                                  // never through a link: the program it points at stays as it is
            i64 out = Sys::open_write(full.c());
            if out < 0 { err("cnf: cannot write " + full + "\n"); ok = false; break; }
            i64 left = size;
            while left > 0 {
                i64 n = left;
                if n > 4096 { n = 4096; }
                if !read_exact(fd, @blk, n) { ok = false; break; }
                Sys::write(out, @blk, n);
                left -= n;
            }
            Sys::close(out);
            i64 mode = tar_number(@h + 100, 8);
            if (mode & 64) != 0 { Sys::chmod(full.c(), MODE_DIR); }          // the x bit of the tar: a program stays a program (0755)
            i64 pad = (512 - size % 512) % 512;
            if pad > 0 && ok { if !read_exact(fd, @blk, pad) { ok = false; } }
        } else if kind == '2' || kind == '1' {                       // a symbolic link, a hard link
            String target = "";
            for i in 157..257 { if h[i] != 0 { target.push(h[i]); } else { break; } }
            if mylink.len > 0 { target = mylink; }
            i64 slash2 = 0 - 1;
            for i in 0..full.len { if full[i] == '/' { slash2 = i; } }
            if slash2 > 0 { make_dir(full.slice(0, slash2)); }
            Sys::unlink(full.c());
            i64 lr = 0;
            if kind == '2' {
                // a package of cnf-pkg (checked by its sha256) may point to a path of the prefix
                if target.len == 0 || (target[0] == '/' && !tar_record) { err("cnf: a link in the tar is not allowed: " + name + "\n"); ok = false; break; }
                if tar_record && target.starts_with(BUILT_FOR) {                  // the packages were built for the folder of another app
                    String here = dir + "/" + target.slice(BUILT_FOR.len, target.len);
                    target = here + "";
                }
                lr = Sys::symlink(target.c(), full.c());
            } else {
                String from = dir + "/" + target;
                lr = Sys::link(from.c(), full.c());
                if lr < 0 && install_file(from, full) { lr = 0; }          // a system that refuses hard links (Android): a copy
            }
            if lr < 0 { err("cnf: cannot make the link " + full + ": " + Error::reason(lr) + "\n"); ok = false; break; }
        } else {
            i64 skip = (size + 511) / 512 * 512;                    // another kind of entry (a link ...): skipped
            while skip > 0 {
                i64 n = skip;
                if n > 4096 { n = 4096; }
                if !read_exact(fd, @blk, n) { ok = false; break; }
                skip -= n;
            }
        }
    }
    Sys::close(fd);
    return ok;
}

void remove_tree(String path) {
    char lnk[8];
    if Sys::readlink(path.c(), @lnk, 8) >= 0 { Sys::unlink(path.c()); return; }       // a link is taken away itself: what it points at is not touched
    if Dir::exists(path) {
        switch Dir::list(path) {
            Result::Ok(names): { for i in 0..names.len { remove_tree(path + "/" + names[i]); } }
            Result::Err(e): { }
        }
        Dir::remove(path);
    } else { Fs::remove(path); }
}

// ---- asking the person: install, update and unstall ask first at a terminal ( -y does not ask; a script has nobody to ask )
bool g_yes;                   // -y was given
bool g_agreed;                // the person said yes to this already (a package that turns out to be a tool is not asked twice)

bool person_agrees(String question) {
    if g_yes || g_agreed || Sys::isatty(0) != 0 { return true; }
    jout << question << " [y/n] ";
    String a = Input::line().trim();
    return a == "y" || a == "Y" || a == "yes";
}

String list_text(String[] names) {
    String s = "";
    for i in 0..names.len { if i > 0 { s.append(", "); } s.append(names[i]); }
    return s;
}

// ---- the log of what ex did (history.j has the commands): one line  SECONDS ACTION NAME VERSION OLD  in .ex-history next to ex
String history_file(String dir) { return dir + "/.cnf-history"; }

void history_add(String dir, String action, String name, String ver, String old) {
    String f = history_file(dir);
    String text = "";
    if Fs::exists(f) { switch Fs::read_text(f) { Result::Ok(t): { text = t + ""; } Result::Err(e): { } } }
    text.append(stg(Time::now_ms() / 1000) + " " + action + " " + name + " " + ver + " " + old + "\n");
    Fs::write_text(f, text);
}

String[] history_lines(String dir) {
    String[] out = arr(8);
    String f = history_file(dir);
    if !Fs::exists(f) { return out; }
    switch Fs::read_text(f) {
        Result::Ok(t): { String[] ls = t.split("\n"); for i in 0..ls.len { if ls[i].trim().len > 0 { out.push(ls[i].trim() + ""); } } }
        Result::Err(e): { }
    }
    return out;
}


bool g_installed_any;               // programs were installed by pkg_install_all in this run

// ---- A to Z (owner 2026-12-23): every list that cnf prints is sorted by name, case ignored (ties by the whole text)
// the name of a line: up to the first space, | or tab
String az_name(String line) {
    String o = "";
    for i in 0..line.len {
        char ch = line[i];
        if ch == ' ' || ch == '|' || ch == '\t' { break; }
        if ch >= 'A' && ch <= 'Z' { o.push((char)(ch + 32)); } else { o.push(ch); }
    }
    return o;
}

// -1, 0 or 1: a before b
i64 az_cmp(String a, String b) {
    String ka = az_name(a);
    String kb = az_name(b);
    i64 n = ka.len;
    if kb.len < n { n = kb.len; }
    for i in 0..n {
        if ka[i] < kb[i] { return 0 - 1; }
        if ka[i] > kb[i] { return 1; }
    }
    if ka.len < kb.len { return 0 - 1; }
    if ka.len > kb.len { return 1; }
    String la = a.lower();
    String lb = b.lower();
    if la < lb { return 0 - 1; }
    if la > lb { return 1; }
    if a < b { return 0 - 1; }
    if a > b { return 1; }
    return 0;
}

// sorts the array in place A to Z by the name at the start of each line (insertion sort: the lists are some hundreds of lines)
void sort_az(String[] a) {
    for i in 1..a.len {
        String x = a[i] + "";
        i64 j = i - 1;
        while j >= 0 {
            String prev = a[j] + "";
            if az_cmp(prev, x) <= 0 { break; }
            a[j + 1] = prev;
            j -= 1;
        }
        a[j + 1] = x;
    }
}
