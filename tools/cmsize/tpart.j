// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// tarj and gzj: tar archives (also .tar.gz / .tgz) and gzip files. One program: it acts as gzj or as tarj by its name (a link or a copy).

i64 t_fail(String who, String msg) {
    jerr << who << ": " << msg << "\n";
    return 1;
}

String t_stdin_bytes() {
    String r = "";
    char buf[8192];
    i64 n = Sys::read(0, @buf, 8192);
    while n > 0 {
        for i in 0..n { r.push(buf[i]); }
        n = Sys::read(0, @buf, 8192);
    }
    return r;
}

void t_make_parents(String path) {
    String dir = Path::parent(path);
    if dir.len > 0 && !Dir::exists(dir) { Dir::make_all(dir); }
}

bool t_safe_name(String name) {
    if name.len == 0 || name[0] == '/' { return false; }
    String[] parts = name.split("/");
    for i in 0..parts.len { if parts[i] == ".." { return false; } }
    return true;
}

// the mode (low 12 bits) and the modification time of a file
i64 t_file_mode(String path) {
    char st[128];
    if Sys::stat(path.c(), @st) != 0 { return 420; }
    i64 m = (st[16] & 255) | ((st[17] & 255) << 8);
    return m & 4095;
}
i64 t_file_mtime(String path) {
    char st[128];
    if Sys::stat(path.c(), @st) != 0 { return 0; }
    i64 t = 0;
    for i in 0..8 { t = t | ((st[88 + i] & 255) << (8 * i)); }
    return t;
}

// ---------------------------------------------------------------- tar
String t_octal(i64 v, i64 width) {                       // width - 1 digits and a zero byte
    String r = "";
    for i in 0..width - 1 { r.push((char)(48 + ((v >> (3 * (width - 2 - i))) & 7))); }
    r.push((char)0);
    return r;
}
void t_put_field(String h, String s, i64 width) {         // text padded with zero bytes
    for i in 0..width { if i < s.len { h.push(s[i]); } else { h.push((char)0); } }
}

String tar_out;

void t_tar_add(String name, String data, bool isdir, i64 mode, i64 mtime) {
    String nm = name;
    String prefix = "";
    if nm.len > 100 {                                     // ustar: the part before a / goes to the prefix field
        i64 cut = -1;
        for i in 0..nm.len { if nm[i] == '/' && nm.len - i - 1 <= 100 && i <= 155 && nm.len - i - 1 > 0 { cut = i; break; } }
        if cut < 0 { jerr << "tarj: name too long, skipped: " << name << "\n"; return; }
        prefix = nm.slice(0, cut);
        nm = nm.slice(cut + 1, nm.len);
    }
    String h = "";
    t_put_field(h, nm, 100);
    h.append(t_octal(mode, 8));
    h.append(t_octal(0, 8));
    h.append(t_octal(0, 8));
    i64 dl = data.len;
    if isdir { dl = 0; }
    h.append(t_octal(dl, 12));
    h.append(t_octal(mtime, 12));
    for i in 0..8 { h.push(' '); }                        // the checksum counts these as spaces
    if isdir { h.push('5'); } else { h.push('0'); }
    t_put_field(h, "", 100);
    t_put_field(h, "ustar", 6);
    h.push('0'); h.push('0');
    t_put_field(h, "", 32);
    t_put_field(h, "", 32);
    t_put_field(h, "", 8);
    t_put_field(h, "", 8);
    t_put_field(h, prefix, 155);
    t_put_field(h, "", 12);
    i64 sum = 0;
    for i in 0..512 { sum += h[i] & 255; }
    String c = t_octal(sum, 7);
    for i in 0..7 { h[148 + i] = c[i]; }
    h[155] = ' ';
    tar_out.append(h);
    if !isdir {
        tar_out.append(data);
        i64 pad = (512 - data.len % 512) % 512;
        for i in 0..pad { tar_out.push((char)0); }
    }
}

void t_add_path(String path, String name, bool quiet) {
    if Dir::exists(path) {
        String dname = name;
        if !dname.ends_with("/") { dname = dname + "/"; }
        t_tar_add(dname, "", true, t_file_mode(path), t_file_mtime(path));
        if !quiet { jout << "  adding " << dname << "\n"; }
        Result<String[], Error> r = Dir::list(path);
        if r.is_ok() {
            String[] names = r.take();
            names.sort();
            for i in 0..names.len { t_add_path(Path::join(path, names[i]), Path::join(name, names[i]), quiet); }
        }
        return;
    }
    bool ok = false;
    String t = read_bin(path, @ok);
    if !ok { jerr << "tarj: cannot read " << path << "\n"; return; }
    t_tar_add(name, t, false, t_file_mode(path), t_file_mtime(path));
    if !quiet { jout << "  adding " << name << "\n"; }
}

i64 t_parse_octal(String s, i64 from, i64 n) {
    i64 v = 0;
    for i in from..from + n {
        i64 c = s[i] & 255;
        if c >= 48 && c <= 55 { v = v * 8 + (c - 48); } else if v > 0 || c == 0 { if c == 0 || c == 32 { if v > 0 { break; } } }
    }
    return v;
}
String t_field_text(String s, i64 from, i64 n) {
    String r = "";
    for i in from..from + n { if s[i] == 0 { break; } r.push(s[i]); }
    return r;
}

// the data of a .tar: gunzip it when it starts with the gzip bytes
String t_tar_data(String raw, bool^ ok) {
    ok[0] = true;
    if raw.len > 2 && (raw[0] & 255) == 31 && (raw[1] & 255) == 139 { return Gzip::unpack(raw, ok); }
    return raw;
}

// walks the archive: list = only names, otherwise extract into dest
i64 t_tar_walk(String raw, String dest, bool list, bool quiet) {
    bool ok = false;
    String t = t_tar_data(raw, @ok);
    if !ok { return t_fail("tarj", "the gzip data is damaged"); }
    i64 p = 0;
    String longname = "";
    i64 count = 0;
    while p + 512 <= t.len {
        bool zero = true;
        for i in 0..512 { if t[p + i] != 0 { zero = false; break; } }
        if zero { break; }
        String name = t_field_text(t, p, 100);
        String pre = t_field_text(t, p + 345, 155);
        if pre.len > 0 { name = pre + "/" + name; }
        i64 mode = t_parse_octal(t, p + 100, 8);
        i64 size = t_parse_octal(t, p + 124, 12);
        i64 type = t[p + 156] & 255;
        i64 sum = t_parse_octal(t, p + 148, 8);
        i64 calc = 0;
        for i in 0..512 { if i >= 148 && i < 156 { calc += 32; } else { calc += t[p + i] & 255; } }
        if calc != sum { return t_fail("tarj", "the header checksum is wrong (this is not a tar file, or it is damaged)"); }
        if p + 512 + size > t.len { return t_fail("tarj", "the archive ends too early"); }
        String data = t.slice(p + 512, p + 512 + size);
        p += 512 + ((size + 511) / 512) * 512;
        if type == 76 { longname = t_field_text(data, 0, data.len); continue; }          // GNU: a long name comes first
        if type == 120 {                                                                // pax: path=... records
            i64 q = 0;
            while q < data.len {
                i64 sp = q;
                while sp < data.len && data[sp] != ' ' { sp += 1; }
                i64 rl = 0;
                for k in q..sp { rl = rl * 10 + ((data[k] & 255) - 48); }
                if rl <= 0 { break; }
                String rec = data.slice(sp + 1, q + rl - 1);
                if rec.starts_with("path=") { longname = rec.slice(5, rec.len); }
                q += rl;
            }
            continue;
        }
        if longname.len > 0 { name = longname; longname = ""; }
        if type == 103 || type == 120 { continue; }
        bool isdir = type == 53 || name.ends_with("/");
        if type != 0 && type != 48 && type != 53 { if !quiet || list { jerr << "tarj: skipped (a link or a special file): " << name << "\n"; } continue; }
        count += 1;
        if list { jout << name << "\n"; continue; }
        if !t_safe_name(name) { jerr << "tarj: unsafe name skipped: " << name << "\n"; continue; }
        String target = name;
        if dest.len > 0 { target = Path::join(dest, name); }
        if isdir { Dir::make_all(target); }
        else {
            t_make_parents(target);
            Result<i64, Error> w = Fs::write_text(target, data);
            if !w.is_ok() { jerr << "tarj: cannot write " << target << "\n"; continue; }
            Sys::chmod(target.c(), mode & 511);
        }
        if !quiet { jout << "  extracted " << name << "\n"; }
    }
    if count == 0 && !list { jerr << "tarj: nothing in the archive\n"; }
    return 0;
}

// ---- the standard of docs/CLI-STANDARD.md: pages, a wrong command or flag marked with the word that was meant
i64 t_typo_cost(String a, String b) {
    i64 d[1681];
    i64 n = a.len; i64 m = b.len;
    if n > 40 || m > 40 { return 99; }
    for i = 0 < n + 1; i++ { d[i * 41] = i; }
    for j = 0 < m + 1; j++ { d[j] = j; }
    for i = 1 < n + 1; i++ {
        for j = 1 < m + 1; j++ {
            i64 sub = 1; if a[i - 1] == b[j - 1] { sub = 0; }
            i64 v = d[(i - 1) * 41 + j - 1] + sub;
            i64 u = d[(i - 1) * 41 + j] + 1; if u < v { v = u; }
            i64 l = d[i * 41 + j - 1] + 1; if l < v { v = l; }
            if i > 1 && j > 1 {
                if a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1] { i64 tr = d[(i - 2) * 41 + j - 2] + 1; if tr < v { v = tr; } }
            }
            d[i * 41 + j] = v;
        }
    }
    return d[n * 41 + m];
}

String t_nearest_word(String w, String words) {
    String best = "";
    i64 cost = 99;
    String one = "";
    for i = 0 < words.len + 1; i++ {
        bool end = i == words.len;
        if !end { end = words[i] == ' '; }
        if end {
            if one.len > 0 {
                i64 c = t_typo_cost(w + "", one + "");
                bool starts = false;
                if w.len >= 2 { starts = one.starts_with(w + ""); }
                if starts { c = 1; }
                if c < cost { cost = c; best = one + ""; }
            }
            one = "";
        } else { one = one + words[i]; }
    }
    i64 most = 2; if w.len <= 3 { most = 1; }
    if cost > most { return ""; }
    return best;
}

i64 t_wrong_word(String what, String word, String words) {
    jerr << "tarj: unknown " << what << " \"" << word << "\"\n\n  tarj " << word << "\n       ";
    for i = 0 < word.len; i++ { jerr << "^"; }
    jerr << "\n";
    String near = t_nearest_word(word + "", words + "");
    if near.len > 0 { jerr << "\ndid you mean:  tarj " << near << "\n"; }
    String label = "commands"; if what == "flag" { label = "flags"; }
    jerr << "\n" << label << ": " << words << "\nsee: tarj help\n";
    return 2;
}

bool t_help_page(String c) {
    if c == "c" { jout << "USAGE   tarj c OUT.tar[.gz] FILES-OR-FOLDERS... [-q]\n\nMakes an archive. .gz or .tgz in the name: it is also packed with gzip. -q: say nothing.\nEXAMPLES   tarj c a.tar.gz src docs      tarj c a.tar notes.txt\n"; return true; }
    if c == "x" { jout << "USAGE   tarj x FILE [-o DIR] [-q]\n\nExtracts an archive (a .gz inside is found by itself) here or into DIR.\nEXAMPLES   tarj x a.tar.gz      tarj x a.tar -o out\n"; return true; }
    if c == "t" { jout << "USAGE   tarj t FILE\n\nLists the names in an archive.\nEXAMPLES   tarj t a.tar.gz\n"; return true; }
    if c == "gzj" { jout << "USAGE   gzj FILE | gzj -d FILE.gz | gzj -c FILE\n\nPacks or unpacks one file with gzip (-k keeps the original).\nEXAMPLES   gzj notes.txt      gzj -d notes.txt.gz\n"; return true; }
    return false;
}

i64 t_do_tarj(String[] a) {
    if a.len < 3 {
        jerr << "tarj c OUT.tar[.gz] files...    make an archive (.gz or .tgz in the name: also gzip)\n";
        jerr << "tarj x FILE [-o DIR] [-q]       extract (a .gz inside is found by itself)\n";
        jerr << "tarj t FILE                     list the names\n";
        return 2;
    }
    String cmd = a[1];
    bool quiet = false;
    String outdir = "";
    String[] files = arr(8);
    i64 i = 2;
    while i < a.len {
        if a[i] == "-q" { quiet = true; i += 1; }
        else if a[i] == "-o" && i + 1 < a.len { outdir = a[i + 1] + ""; i += 2; }
        else if a[i].len > 1 && a[i][0] == '-' { return t_wrong_word("flag", a[i] + "", "-q -o"); }
        else { files.push(a[i] + ""); i += 1; }
    }
    if cmd == "c" {
        if files.len < 2 { return t_fail("tarj", "c needs OUT.tar and at least one file or folder"); }
        tar_out = "";
        for k in 1..files.len {
            if !Dir::exists(files[k]) && !Fs::exists(files[k]) { return t_fail("tarj", files[k] + ": no such file"); }
            String nm = files[k];
            while nm.len > 1 && nm.ends_with("/") { nm = nm.slice(0, nm.len - 1); }
            t_add_path(files[k], nm, quiet);
        }
        for k in 0..1024 { tar_out.push((char)0); }
        String out = files[0];
        String data = tar_out;
        if out.ends_with(".gz") || out.ends_with(".tgz") { data = Gzip::pack(tar_out); }
        Result<i64, Error> w = Fs::write_text(out, data);
        if !w.is_ok() { return t_fail("tarj", "cannot write " + out); }
        return 0;
    }
    if cmd == "x" || cmd == "t" {
        if files.len < 1 { return t_fail("tarj", cmd + " needs a file"); }
        bool ok = false;
        String raw = read_bin(files[0], @ok);
        if !ok { return t_fail("tarj", "cannot read " + files[0]); }
        if outdir.len > 0 { Dir::make_all(outdir); }
        return t_tar_walk(raw, outdir, cmd == "t", quiet);
    }
    return t_wrong_word("command", cmd + "", "c x t help");
}

// ---------------------------------------------------------------- gzj
i64 t_do_gzj(String[] a) {
    bool dec = false;
    bool keep = false;
    bool tostd = false;
    String file = "";
    for i in 1..a.len {
        if a[i] == "-d" { dec = true; }
        else if a[i] == "-k" { keep = true; }
        else if a[i] == "-c" { tostd = true; }
        else { file = a[i] + ""; }
    }
    if file.len == 0 && !tostd {
        jerr << "gzj FILE            make FILE.gz (FILE is removed; -k keeps it)\n";
        jerr << "gzj -d FILE.gz      open it again\n";
        jerr << "gzj -c [-d] [FILE]  write to the screen / a pipe; with no FILE: read the input\n";
        return 2;
    }
    String data = "";
    if file.len == 0 { data = t_stdin_bytes(); }
    else {
        bool ok = false;
        data = read_bin(file, @ok);
        if !ok { return t_fail("gzj", "cannot read " + file); }
    }
    String res = "";
    if dec {
        bool ok2 = false;
        res = Gzip::unpack(data, @ok2);
        if !ok2 { return t_fail("gzj", "not a gzip file, or it is damaged"); }
    } else { res = Gzip::pack(data); }
    if tostd {
        i64 off = 0;
        while off < res.len {
            i64 n = res.len - off;
            if n > 8192 { n = 8192; }
            char buf[8192];
            for k in 0..n { buf[k] = res[off + k]; }
            Sys::write(1, @buf, n);
            off += n;
        }
        return 0;
    }
    String target = "";
    if dec {
        if !file.ends_with(".gz") { return t_fail("gzj", file + ": the name must end with .gz"); }
        target = file.slice(0, file.len - 3);
    } else { target = file + ".gz"; }
    if Fs::exists(target) { return t_fail("gzj", target + " exists already"); }
    Result<i64, Error> w = Fs::write_text(target, res);
    if !w.is_ok() { return t_fail("gzj", "cannot write " + target); }
    if !keep { Fs::remove(file); }
    return 0;
}

i64 t_main() {
    String[] args = Env::args();
    if args.len > 1 && args[1] == "--version" { jout << "tarj 0.1.3\n"; return 0; }
    if args.len >= 3 && args[1] == "help" {
        if t_help_page(args[2] + "") { return 0; }
        jerr << "tarj: no help page \"" << args[2] << "\"\npages: c x t gzj\nsee: tarj help\n";
        return 2;
    }
    if args.len >= 3 && (args[2] == "--help" || args[2] == "-h") {
        String hc = args[1] + "";
        if t_help_page(hc) { return 0; }
    }
    if args.len > 1 && (args[1] == "--help" || args[1] == "-h" || args[1] == "help") {
        jout << "tarj c OUT.tar[.gz] files...    make an archive (.gz or .tgz in the name: also gzip)\n";
        jout << "tarj x FILE [-o DIR] [-q]       extract (a .gz inside is found by itself)\n";
        jout << "tarj t FILE                     list the names\n";
        jout << "gzj FILE | gzj -d FILE.gz | gzj -c FILE    pack / unpack one file with gzip (-k keeps the original)\n";
        return 0;
    }
    if args.len > 1 && args[1] == "--install" {
        String self = "";
        self.append((char^)Sys::arg(0));
        String dir = Path::parent(self);
        if dir.len == 0 { dir = "."; }
        String link = Path::join(dir, "gzj");
        if !Fs::exists(link) { Sys::symlink("tarj".c(), link.c()); }
        jout << "tarj: gzj linked in " << dir << "\n";
        return 0;
    }
    String app = Path::name(args[0]);
    if app == "gzj" { return t_do_gzj(args); }
    if app == "tarj" { return t_do_tarj(args); }
    if args.len > 1 && args[1] == "gzj" { String[] r = arr(args.len); for i in 1..args.len { r.push(args[i]); } return t_do_gzj(r); }
    if args.len > 1 && args[1] == "tarj" { String[] r = arr(args.len); for i in 1..args.len { r.push(args[i]); } return t_do_tarj(r); }
    jerr << "tarj: tar files      gzj: gzip files.   tarj c|x|t ...   gzj [-d] FILE\n";
    return 2;
}
