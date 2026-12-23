// cnfdb.j: installing a package file (NAME-VERSION-PLATFORM.cpk, made by `cnf build --recipe`) with an exact record of its files (orders/CNF-PKG-SYSTEM.md, section 3).
// The record of a package is  $CNF_HOME/db/NAME  (default CNF_HOME is ~/.cnf):  first lines "version V", "platform P", "depends D", then one line  SHA256  PATH  for every file.
// The files go below the prefix ($CNF_PREFIX or --prefix, default CNF_HOME). `remove`, `files`, `which`, `verify`, `rollback` read the record: they are exact.

// a .cpk file made by `cnf build --recipe` is a gzip tar (the first two bytes 1f 8b); the .cpk of a program (cnf install FILE.cpk of an app) is a zip (PK)
bool cdb_is_gzip(String file) {
    switch Fs::read_bytes(file) {
        Result::Ok(z): { return z.len >= 2 && z[0] == 31 && z[1] == 139; }
        Result::Err(e): { return false; }
    }
    return false;
}

String cdb_home() { return env_or("CNF_HOME", env_or("HOME", ".") + "/.cnf"); }
String cdb_file(String name) { return cdb_home() + "/db/" + name; }
bool cdb_has(String name) {
    if !name_ok(name) { return false; }
    String f = cdb_file(name);
    return Fs::exists(f);
}

String cdb_text(String name) {
    String t = "";
    switch Fs::read_text(cdb_file(name)) { Result::Ok(x): { t = x; } Result::Err(e): { } }
    return t;
}

// the sha256 and the path of the line of a file record, or "" when the line is not one (the header lines have no two spaces)
String cdb_line_path(String l) {
    i64 k = l.find("  ");
    if k != 64 { return ""; }
    return l.slice(66, l.len) + "";
}

// the package that owns a path ("" when none); `skip` is a name that does not count (the package that is installed now)
String cdb_owner(String rel, String skip) {
    switch Dir::list(cdb_home() + "/db") {
        Result::Ok(names): {
            for i in 0..names.len {
                String n = names[i] + "";
                if n == skip || n.ends_with(".prev") { continue; }
                String[] ls = cdb_text(n).split("\n");
                for j in 0..ls.len { if cdb_line_path(ls[j] + "") == rel { return n; } }
            }
        }
        Result::Err(e): { }
    }
    return "";
}

bool cdb_sh(String cmd) {
    String[] a = arr(2);
    a.push("-c");
    a.push(cmd);
    Result<i64, Error> r = Proc::run("sh", a);
    if !r.is_ok() { return false; }
    return r.take() == 0;
}

bool cdb_path_ok(String rel) { return rel.len > 0 && !rel.starts_with("/") && !rel.contains("..") && !rel.contains("'"); }

// the words of a META file: name, version, platform, depends; the files into `files`/`hashes`
String cdb_meta(String text, String key) {
    String[] ls = text.split("\n");
    for i in 0..ls.len {
        String l = ls[i] + "";
        if l.starts_with(key + " ") { return l.slice(key.len + 1, l.len).trim() + ""; }
    }
    return "";
}

// copies the files of a record into a folder (the rollback copy)
void cdb_save(String name, String prefix) {
    String keep = cdb_home() + "/rollback/" + name;
    remove_tree(keep);
    make_dir(cdb_home() + "/rollback"); make_dir(keep);
    String[] ls = cdb_text(name).split("\n");
    for i in 0..ls.len {
        String p = cdb_line_path(ls[i] + "");
        if p.len == 0 { continue; }
        cdb_sh("mkdir -p \"$(dirname '" + keep + "/files/" + p + "')\" && cp '" + prefix + "/" + p + "' '" + keep + "/files/" + p + "' 2>/dev/null");
    }
    cdb_sh("cp '" + cdb_file(name) + "' '" + keep + "/record'");
}

// 0 installed; 1 refused (a file differs from META, a conflict) or a failure; 2 the words
// every file under dir (relative names) into out; false when there is a link (a package does not carry links: they could point anywhere) or a folder that cannot be read
bool cdb_walk(String dir, String rel, String[] out) {
    switch Dir::list(dir) {
        Result::Ok(names): {
            for i in 0..names.len {
                String n = names[i] + "";
                String full = dir + "/" + n;
                String r = n;
                if rel.len > 0 { r = rel + "/" + n; }
                char lb[8];
                if Sys::readlink(full.c(), @lb, 8) >= 0 { return false; }
                if Dir::exists(full) { if !cdb_walk(full, r, out) { return false; } }
                else { out.push(r); }
            }
        }
        Result::Err(e): { return false; }
    }
    return true;
}

i64 cmd_install_cnfpkg(String file, String prefix, bool force) {
    String home = cdb_home();
    String work = home + "/tmp/unpack";
    remove_tree(work);
    make_dir(home); make_dir(home + "/tmp"); make_dir(work); make_dir(home + "/db");
    if !Fs::exists(file) { jerr << "cnf: install: cannot read " << file << "\n"; return 2; }
    if !untar(file, work) { jerr << "cnf: install: " << file << " is not a package file\n"; remove_tree(work); return 1; }
    String meta = "";
    switch Fs::read_text(work + "/META") { Result::Ok(x): { meta = x; } Result::Err(e): { jerr << "cnf: install: " << file << " has no META\n"; remove_tree(work); return 1; } }
    String name = cdb_meta(meta, "name");
    String ver = cdb_meta(meta, "version");
    if !name_ok(name) || ver.len == 0 { jerr << "cnf: install: the META of " << file << " has no good name or version\n"; remove_tree(work); return 1; }
    String[] ml = meta.split("\n");
    String[] paths = arr(16);
    String[] sums = arr(16);
    for i in 0..ml.len {
        String l = (ml[i] + "");
        if !l.starts_with("file ") { continue; }
        String rest = l.slice(5, l.len) + "";
        i64 sp = rest.find(" ");
        if sp != 64 { jerr << "cnf: install: a bad file line in META: " << l << "\n"; remove_tree(work); return 1; }
        String rel = rest.slice(65, rest.len) + "";
        String want = rest.slice(0, 64) + "";
        if !cdb_path_ok(rel) { jerr << "cnf: install: the path '" << rel << "' is not allowed in a package\n"; remove_tree(work); return 1; }
        String have = "";
        switch Sha256::file(work + "/files/" + rel) { Result::Ok(h): { have = h; } Result::Err(e): { } }
        if have != want { jerr << "cnf: install: " << rel << " does not match its sha256 in META: nothing was installed\n"; remove_tree(work); return 1; }
        String owner = cdb_owner(rel, name);
        if owner.len > 0 && !force { jerr << "cnf: install: " << rel << " belongs to " << owner << " (--force to take it): nothing was installed\n"; remove_tree(work); return 1; }
        paths.push(rel);
        sums.push(want);
    }
    String[] found = arr(16);
    if !cdb_walk(work + "/files", "", found) { jerr << "cnf: install: " << file << " holds a link or a file that cannot be read: nothing was installed\n"; remove_tree(work); return 1; }
    for i in 0..found.len {
        bool listed = false;
        for j in 0..paths.len { if paths[j] == found[i] { listed = true; } }
        if !listed { jerr << "cnf: install: " << found[i] << " is in the package but not in its META (nothing is installed that was not checked)\n"; remove_tree(work); return 1; }
    }
    if prefix.contains("'") { jerr << "cnf: install: the prefix must not hold a quote\n"; remove_tree(work); return 1; }
    bool upgrade = cdb_has(name);
    if upgrade { cdb_save(name, prefix); }
    make_dir(prefix);
    if !cdb_sh("cp -R '" + work + "/files/.' '" + prefix + "/'") { jerr << "cnf: install: cannot copy the files into " << prefix << "\n"; remove_tree(work); return 1; }
    String rec = "version " + ver + "\nplatform " + cdb_meta(meta, "platform") + "\ndepends " + cdb_meta(meta, "depends") + "\n";
    for i in 0..paths.len { rec = rec + sums[i] + "  " + paths[i] + "\n"; }
    if !Fs::write_bytes(cdb_file(name), rec).is_ok() { jerr << "cnf: install: cannot write the record of " << name << "\n"; return 1; }
    remove_tree(work);
    jout << "cnf: installed " << name << " " << ver << " (" << paths.len << " files) into " << prefix << pick_text(upgrade, " (the old version can come back: cnf rollback " + name + ")", "") << "\n";
    return 0;
}

i64 cmd_cdb_remove(String name, String prefix) {
    if !cdb_has(name) { jerr << "cnf: remove: " << name << " is not installed by a package file\n"; return 1; }
    String[] ls = cdb_text(name).split("\n");
    i64 n = 0;
    for i in 0..ls.len {
        String p = cdb_line_path(ls[i] + "");
        if p.len == 0 || !cdb_path_ok(p) { continue; }
        Fs::remove(prefix + "/" + p);
        cdb_sh("rmdir -p \"$(dirname '" + prefix + "/" + p + "')\" 2>/dev/null");
        n++;
    }
    Fs::remove(cdb_file(name));
    jout << "cnf: removed " << name << " (" << n << " files)\n";
    return 0;
}

i64 cmd_cdb_files(String name) {
    if !cdb_has(name) { jerr << "cnf: files: " << name << " is not installed by a package file\n"; return 1; }
    String[] ls = cdb_text(name).split("\n");
    for i in 0..ls.len { String p = cdb_line_path(ls[i] + ""); if p.len > 0 { jout << p << "\n"; } }
    return 0;
}

i64 cmd_cdb_which(String path, String prefix) {
    String rel = path;
    if rel.starts_with(prefix + "/") { rel = rel.slice(prefix.len + 1, rel.len) + ""; }
    String o = cdb_owner(rel, "");
    if o.len == 0 { jerr << "cnf: which: no package owns " << path << "\n"; return 1; }
    jout << o << "\n";
    return 0;
}

// 0 every file is as it was installed; 1 something is missing or changed (each is named)
i64 cmd_cdb_verify(String name, String prefix) {
    if !cdb_has(name) { jerr << "cnf: verify: " << name << " is not installed by a package file\n"; return 1; }
    String[] ls = cdb_text(name).split("\n");
    i64 bad = 0;
    i64 n = 0;
    for i in 0..ls.len {
        String l = ls[i] + "";
        String p = cdb_line_path(l);
        if p.len == 0 { continue; }
        n++;
        String have = "";
        switch Sha256::file(prefix + "/" + p) { Result::Ok(h): { have = h; } Result::Err(e): { } }
        if have.len == 0 { jout << "missing   " << p << "\n"; bad++; }
        else if have != l.slice(0, 64) { jout << "changed   " << p << "\n"; bad++; }
    }
    if bad == 0 { jout << "cnf: " << name << ": " << n << " files are as they were installed\n"; return 0; }
    return 1;
}

i64 cmd_cdb_rollback(String name, String prefix) {
    String keep = cdb_home() + "/rollback/" + name;
    if !Fs::exists(keep + "/record") { jerr << "cnf: rollback: there is no older version of " << name << " kept\n"; return 1; }
    cmd_cdb_remove(name, prefix);
    if !cdb_sh("cp -R '" + keep + "/files/.' '" + prefix + "/' && cp '" + keep + "/record' '" + cdb_file(name) + "'") { jerr << "cnf: rollback: cannot restore " << name << "\n"; return 1; }
    remove_tree(keep);
    jout << "cnf: " << name << " is back to the version before\n";
    return 0;
}
