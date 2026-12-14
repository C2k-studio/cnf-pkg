// charfile.j: the .char file of cmsize (designed by the AI at the request of the owner, who chose the name .char; adjustable).
// The container of design 45 (.cpk) with the magic CHR1, and every file deflated when that makes it smaller:
//   "CHR1" | u16 format(1) | u16 flags(0) | u32 note size | u32 files | note (text, may be empty) |
//   per entry: u16 path length, path, u32 real size, u16 mode, u8 kind (0 file, 1 folder), u8 packed (1 = deflated),
//              64 hex chars SHA-256 of the real bytes, u32 place in the data, u32 stored size |
//   the data | 64 hex chars SHA-256 of everything above.   Numbers are little-endian.

void char_walk(String root, String rel, String[] paths) {
    String dir = root;
    if rel.len > 0 { dir = root + "/" + rel; }
    switch Dir::list(dir) {
        Result::Ok(names): {
            for i in 0..names.len {
                String n = names[i] + "";
                if n == "." || n == ".." { continue; }
                String r = n + "";
                if rel.len > 0 { r = rel + "/" + n; }
                paths.push(r);
                if Dir::exists(root + "/" + r) { char_walk(root, r, paths); }
            }
        }
        Result::Err(e): { }
    }
}

i64 char_pack(String out, String[] inputs, bool quiet) {
    String[] paths = arr(16);
    String[] roots = arr(16);
    for k in 0..inputs.len {
        String in = inputs[k] + "";
        paths.push(Path::name(in));
        roots.push(Path::parent(in));
        if Dir::exists(in) {
            String[] sub = arr(8);
            char_walk(in, "", sub);
            for i in 0..sub.len { paths.push(Path::name(in) + "/" + sub[i]); roots.push(Path::parent(in)); }
        }
    }
    String table = "";
    String data = "";
    for i in 0..paths.len {
        String p = paths[i] + "";
        String full = p;
        if roots[i].len > 0 { full = roots[i] + "/" + p; }
        bool isdir = Dir::exists(full);
        String bytes = "";
        if !isdir {
            bool ok = false;
            bytes = read_bin(full, @ok);
            if !ok { jerr << "cmsize: cannot read " << full << "\n"; return 1; }
        }
        String stored = bytes;
        i64 packed = 0;
        if !isdir && bytes.len > 0 {
            String d = deflate_raw(bytes);
            if d.len < bytes.len { stored = d; packed = 1; }
        }
        i64 mode = 420;
        if isdir || p.starts_with("bin/") { mode = 493; }
        put16(table, p.len);
        table.append(p);
        put32(table, bytes.len);
        put16(table, mode);
        i64 kind = 0;
        if isdir { kind = 1; }
        table.push((char)kind);
        table.push((char)packed);
        table.append(Sha256::hex(bytes));
        put32(table, data.len);
        put32(table, stored.len);
        data.append(stored);
        if !quiet { jout << "  " << p << nl; }
    }
    String all = "CHR1";
    put16(all, 1);
    put16(all, 0);
    put32(all, 0);
    put32(all, paths.len);
    all.append(table);
    all.append(data);
    all.append(Sha256::hex(all));
    if !Fs::write_bytes(out, all).is_ok() { jerr << "cmsize: cannot write " << out << "\n"; return 1; }
    return 0;
}

// the entries of a .char: "path|size|mode|kind|packed|sha|place|stored"; g_char_data is where the data starts
i64 g_char_data;
i64 g_char_bad;
String[] char_entries(String z) {
    String[] list = arr(16);
    String[] none = arr(1);
    String magic = "";
    if z.len >= 4 { magic = z.slice(0, 4); }
    if z.len < 16 + 64 || magic != "CHR1" { jerr << "cmsize: this is not a .char file\n"; g_char_bad = 1; return none; }
    String body = z.slice(0, z.len - 64);
    if Sha256::hex(body) != z.slice(z.len - 64, z.len) { jerr << "cmsize: the check sum at the end does not match: the file is damaged or cut\n"; g_char_bad = 1; return none; }
    i64 nsize = le32(z, 8);
    i64 count = le32(z, 12);
    i64 at = 16 + nsize;
    for i in 0..count {
        i64 pl = le16(z, at); at += 2;
        String p = z.slice(at, at + pl); at += pl;
        i64 size = le32(z, at); at += 4;
        i64 mode = le16(z, at); at += 2;
        i64 kind = z[at] & 255; at += 1;
        i64 packed = z[at] & 255; at += 1;
        String sha = z.slice(at, at + 64); at += 64;
        i64 place = le32(z, at); at += 4;
        i64 stored = le32(z, at); at += 4;
        list.push(p + "|" + stg(size) + "|" + stg(mode) + "|" + stg(kind) + "|" + stg(packed) + "|" + sha + "|" + stg(place) + "|" + stg(stored));
    }
    g_char_data = at;
    return list;
}

i64 char_open(String path, String dest, bool list_only, bool quiet) {
    bool ok = false;
    String z = read_bin(path, @ok);
    if !ok { jerr << "cmsize: cannot read " << path << "\n"; return 1; }
    g_char_bad = 0;
    String[] es = char_entries(z);
    if g_char_bad == 1 { return 1; }
    i64 da = g_char_data;
    for i in 0..es.len {
        String[] w = es[i].split("|");
        String p = w[0] + "";
        if list_only { jout << p << "  " << w[1] << " bytes" << nl; continue; }
        if p.starts_with("/") || p.contains("..") { jerr << "cmsize: skipped " << p << " (a path that goes out of the folder)\n"; return 1; }
        String full = dest + "/" + p;
        if w[3] == "1" { Dir::make_all(full); continue; }
        i64 place = w[6].to_int();
        i64 stored = w[7].to_int();
        String bytes = z.slice(da + place, da + place + stored);
        if w[4] == "1" {
            bool iok = false;
            bytes = inflate_raw(bytes, 0, bytes.len, @iok);
            if !iok { jerr << "cmsize: " << p << " does not unpack\n"; return 1; }
        }
        if Sha256::hex(bytes) != w[5] { jerr << "cmsize: " << p << " does not match its SHA-256, nothing more was written\n"; return 1; }
        i64 sl = 0 - 1;
        for k in 0..full.len { if full[k] == '/' { sl = k; } }
        if sl > 0 { Dir::make_all(full.slice(0, sl)); }
        if !Fs::write_bytes(full, bytes).is_ok() { jerr << "cmsize: cannot write " << full << "\n"; return 1; }
        if (w[2].to_int() & 64) != 0 { Sys::chmod(full.c(), MODE_DIR); }
        if !quiet { jout << "  " << p << nl; }
    }
    return 0;
}

// cmsize pack|open|list FILE.char ...
i64 char_command(String cmd, String[] args) {
    String file = args[2] + "";
    bool quiet = false;
    String dest = ".";
    String[] names = arr(8);
    for i in 3..args.len {
        String a = args[i] + "";
        if a == "-q" { quiet = true; }
        else if a == "-o" && i + 1 < args.len { dest = args[i + 1] + ""; }
        else if a == "-f" { dest = file.slice(0, file.len - 5); }
        else if i > 3 && args[i - 1] == "-o" { }
        else { names.push(a); }
    }
    if cmd == "pack" {
        if names.len == 0 { jerr << "cmsize: pack needs files or folders\n"; return 2; }
        return char_pack(file, names, quiet);
    }
    return char_open(file, dest, cmd == "list", quiet);
}
