// cpk.j: the package file .cpk (docs design/45 of the compiler repository): one file of our own, no script inside.
//   "CPK1" | u16 format(1) | u16 flags(0) | u32 manifest size | u32 files | manifest (text) |
//   per file: u16 path length, path, u32 size, u16 mode, u8 type (0 file, 1 folder), 64 hex chars SHA-256, u32 place in the data |
//   the data | 64 hex chars SHA-256 of everything above.  Numbers are little-endian. Packing: a file under bin/ gets mode 0755, any other 0644.

void cpk_walk(String root, String rel, String[] paths) {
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
                if Dir::exists(root + "/" + r) { cpk_walk(root, r, paths); }
            }
        }
        Result::Err(e): { }
    }
}

// cpk pack: DIR holds the files; MANIFEST is text (name, version, ...); the result is written to OUT
bool cpk_pack(String root, String manifest, String out) {
    String[] paths = arr(16);
    cpk_walk(root, "", paths);
    String table = "";
    String data = "";
    for i in 0..paths.len {
        String p = paths[i] + "";
        bool isdir = Dir::exists(root + "/" + p);
        String bytes = "";
        if !isdir {
            bool ok = false;
            bytes = read_bin(root + "/" + p, @ok);
            if !ok { err("cpk: cannot read " + p + "\n"); return false; }
        }
        i64 mode = 420;                                          // 0644
        if isdir || p.starts_with("bin/") { mode = 493; }        // 0755
        put16(table, p.len);
        table.append(p);
        put32(table, bytes.len);
        put16(table, mode);
        i64 kind = 0;
        if isdir { kind = 1; }
        table.push((char)kind);
        table.append(Sha256::hex(bytes));
        put32(table, data.len);
        data.append(bytes);
    }
    String all = "CPK1";
    put16(all, 1);
    put16(all, 0);
    put32(all, manifest.len);
    put32(all, paths.len);
    all.append(manifest);
    all.append(table);
    all.append(data);
    all.append(Sha256::hex(all));
    return Fs::write_bytes(out, all).is_ok();
}

// cpk_open: checks the trailer, the magic and the sizes; false with a message when the file is not a good .cpk
bool cpk_check(String z) {
    String magic = "";
    if z.len >= 4 { magic = z.slice(0, 4); }
    if z.len < 16 + 64 || magic != "CPK1" { err("cpk: this is not a .cpk file\n"); return false; }
    String body = z.slice(0, z.len - 64);
    if Sha256::hex(body) != z.slice(z.len - 64, z.len) { err("cpk: the check sum at the end does not match: the file is damaged or cut\n"); return false; }
    return true;
}

// the entries: each one "path|size|mode|kind|sha|place"; the manifest goes to man, the start of the data to data_at
String g_cpk_man;
i64 g_cpk_data;
String[] cpk_entries(String z) {
    String[] list = arr(16);
    i64 msize = le32(z, 8);
    i64 count = le32(z, 12);
    g_cpk_man = z.slice(16, 16 + msize);
    i64 at = 16 + msize;
    for i in 0..count {
        i64 pl = le16(z, at); at += 2;
        String p = z.slice(at, at + pl); at += pl;
        i64 size = le32(z, at); at += 4;
        i64 mode = le16(z, at); at += 2;
        i64 kind = z[at] & 255; at += 1;
        String sha = z.slice(at, at + 64); at += 64;
        i64 place = le32(z, at); at += 4;
        list.push(p + "|" + stg(size) + "|" + stg(mode) + "|" + stg(kind) + "|" + sha + "|" + stg(place));
    }
    g_cpk_data = at;
    return list;
}

i64 cpk_list(String path) {
    bool ok = false;
    String z = read_bin(path, @ok);
    if !ok || !cpk_check(z) { return 1; }
    String[] es = cpk_entries(z);
    String man = g_cpk_man;
    i64 da = g_cpk_data;
    jout << man;
    if man.len > 0 && man[man.len - 1] != '\n' { jout << nl; }
    jout << "files: " << stg(es.len) << nl;
    for i in 0..es.len { String[] w = es[i].split("|"); jout << "  " << w[0] << "  " << w[1] << " bytes" << nl; }
    return 0;
}

// verify: the trailer and the SHA-256 of every file
i64 cpk_verify(String path) {
    bool ok = false;
    String z = read_bin(path, @ok);
    if !ok || !cpk_check(z) { return 1; }
    String[] es = cpk_entries(z);
    String man = g_cpk_man;
    i64 da = g_cpk_data;
    i64 bad = 0;
    for i in 0..es.len {
        String[] w = es[i].split("|");
        i64 size = w[1].to_int();
        i64 place = w[5].to_int();
        if w[3] == "1" { continue; }
        if Sha256::hex(z.slice(da + place, da + place + size)) != w[4] { err("cpk: " + w[0] + " does not match its SHA-256\n"); bad += 1; }
    }
    if bad == 0 { jout << "ok: " << stg(es.len) << " entries, the check sum and every file match" << nl; return 0; }
    return 1;
}

// extract: the files are written under DEST (a path with .. or a leading / is refused)
i64 cpk_extract(String path, String dest) {
    bool ok = false;
    String z = read_bin(path, @ok);
    if !ok || !cpk_check(z) { return 1; }
    String[] es = cpk_entries(z);
    String man = g_cpk_man;
    i64 da = g_cpk_data;
    for i in 0..es.len {
        String[] w = es[i].split("|");
        String p = w[0] + "";
        if p.starts_with("/") || p.contains("..") { err("cpk: refused the path " + p + "\n"); return 1; }
        i64 size = w[1].to_int();
        i64 place = w[5].to_int();
        String full = dest + "/" + p;
        if w[3] == "1" { Dir::make_all(full); continue; }
        String bytes = z.slice(da + place, da + place + size);
        if Sha256::hex(bytes) != w[4] { err("cpk: " + p + " does not match its SHA-256, nothing more was written\n"); return 1; }
        i64 sl = 0 - 1;
        for k in 0..full.len { if full[k] == '/' { sl = k; } }
        if sl > 0 { Dir::make_all(full.slice(0, sl)); }
        if !Fs::write_bytes(full, bytes).is_ok() { err("cpk: cannot write " + full + "\n"); return 1; }
        if (w[2].to_int() & 64) != 0 { Sys::chmod(full.c(), MODE_DIR); }
    }
    jout << "extracted " << stg(es.len) << " entries to " << dest << nl;
    return 0;
}
