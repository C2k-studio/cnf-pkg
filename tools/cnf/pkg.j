// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// pkg: the packages of cnf-pkg (git, clang, python ...): programs built for the prefix of Jaric. index.json lists them;
// a package is a .tar.gz of the folder usr/ (with links); it is unpacked into the folder that holds usr/ (PREFIX without /usr),
// and the names it put there are written to  usr/var/lib/jcpkg/NAME.list  so it can be removed.

String pkg_index_address() {
    return env_or("JC_PKG_INDEX", "https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/pkg/index.json");
}

// the folder that holds usr/ : JC_PKG_ROOT, else PREFIX without its last part, else ~/.jaric
String pkg_root() {
    String r = env_or("JC_PKG_ROOT", "");
    if r.len > 0 { return r; }
    String p = env_or("PREFIX", "");
    if p.ends_with("/usr") { return p.slice(0, p.len - 4); }
    return env_or("HOME", ".") + "/.jaric";
}

String pkg_state() { return pkg_root() + "/usr/var/lib/jcpkg"; }

// the text of a file ("" when it cannot be read)
String pkg_read(String path) {
    String text = "";
    switch Fs::read_bytes(path) {
        Result::Ok(t): { text = t; }
        Result::Err(e): { }
    }
    return text;
}

// the text of index.json: fetched, or read when the address is a file
String pkg_fetch_index() {
    String addr = pkg_index_address();
    if !addr.starts_with("http") {
        String local = pkg_read(addr);
        if local.len == 0 { err("cnf: cannot read the package index " + addr + "\n"); }
        return local;
    }
    String tmp = pkg_root() + "/.index.tmp";
    make_dir(pkg_root());
    if !download(addr, tmp, true) { err("cnf: cannot fetch the package index " + addr + "\n"); return ""; }
    String fetched = pkg_read(tmp);
    Fs::remove(tmp);
    return fetched;
}


// the packages of the index that bring programs (git clang python rust ...), not the libraries that others need: one line each  "name|version|download size|size on the disk"
String[] pkg_programs(String index) {
    String[] out = arr(16);
    Result<JsonDoc, Error> pj = Json::parse(index);
    switch pj {
        Result::Ok(d): {
            i64 n = d.len(0);
            for i in 0..n {
                i64 e = d.at(0, i);
                i64 nn = d.get(e, "name");
                i64 bn = d.get(e, "bin");
                if nn < 0 || bn < 0 { continue; }
                if d.len(bn) == 0 { continue; }
                String ver = "";
                i64 vn = d.get(e, "version");
                if vn >= 0 { ver = d.text(vn) + ""; }
                i64 size = 0;
                i64 un = d.get(e, "size");
                if un >= 0 { size = d.integer(un); }
                i64 unpacked = 0;
                i64 pn = d.get(e, "unpacked");
                if pn >= 0 { unpacked = d.integer(pn); }
                out.push(d.text(nn) + "|" + ver + "|" + stg(size) + "|" + stg(unpacked));
            }
        }
        Result::Err(e): { }
    }
    return out;
}

// the version of an installed package ("" when it is not installed): the first line of its list file is  NAME VERSION
String pkg_version_here(String name) {
    if !pkg_installed(name) { return ""; }
    String raw = pkg_line(pkg_state(), name + ".list");
    String l = raw.replace("  ", " ") + "";
    String[] w = l.trim().split(" ");
    if w.len >= 2 { return w[1] + ""; }
    return "installed";
}

// the size of a file for people: 1.4 MB, 120 MB, 800 KB
String human_size(i64 n) {
    if n >= 10485760 { return stg((n + 524288) / 1048576) + " MB"; }
    if n >= 1048576 { i64 t = (n * 10 + 524288) / 1048576; return stg(t / 10) + "." + stg(t % 10) + " MB"; }
    if n >= 1024 { return stg((n + 512) / 1024) + " KB"; }
    return stg(n) + " B";
}

// "download X, Y on the disk" for a package of the index (what it says: size and unpacked), "" when the index has no size
String size_words(i64 size, i64 unpacked) {
    if size <= 0 { return ""; }
    String t = human_size(size);
    if unpacked > 0 { return "download " + t + ", " + human_size(unpacked) + " on the disk"; }
    return "download " + t;
}

// "version|url|sha256|dep,dep|size|unpacked" of the package, "" when the index has none of that name
String pkg_entry(String index, String name) {
    String found = "";
    Result<JsonDoc, Error> pj = Json::parse(index);
    switch pj {
        Result::Ok(d): {
            i64 n = d.len(0);
            for i in 0..n {
                i64 e = d.at(0, i);
                i64 nn = d.get(e, "name");
                if nn >= 0 {
                    if d.text(nn) == name {
                        String deps = "";
                        i64 dn = d.get(e, "depends");
                        if dn >= 0 {
                            for k in 0..d.len(dn) {
                                if deps.len > 0 { deps += ","; }
                                deps += d.text(d.at(dn, k));
                            }
                        }
                        String ver = "";
                        String url = "";
                        String sha = "";
                        i64 vn = d.get(e, "version");
                        if vn >= 0 { ver = d.text(vn); }
                        i64 un = d.get(e, "url");
                        if un >= 0 { url = d.text(un); }
                        i64 sn = d.get(e, "sha256");
                        if sn >= 0 { sha = d.text(sn); }
                        i64 szn = d.get(e, "size");
                        i64 upn = d.get(e, "unpacked");
                        i64 sz = 0;
                        i64 up = 0;
                        if szn >= 0 { sz = d.integer(szn); }
                        if upn >= 0 { up = d.integer(upn); }
                        found = ver + "|" + url + "|" + sha + "|" + deps + "|" + stg(sz) + "|" + stg(up);
                    }
                }
            }
        }
        Result::Err(e): { err("cnf: the package index is not valid JSON: " + e.message + "\n"); }
    }
    return found;
}

bool pkg_installed(String name) { return Fs::exists(pkg_state() + "/" + name + ".list"); }

// a script of a package that starts with  #!  and a program of the folder it was built for: the folder is changed to the real one
void relocate_scripts(String root, String names) {
    String built = BUILT_FOR;
    String start = "#!" + built;
    String real = root + "/";
    String[] ls = names.split("\n");
    for i in 0..ls.len {
        if ls[i].len == 0 { continue; }
        String path = root + "/" + ls[i];
        i64 fd = Sys::open_read(path.c());
        if fd < 0 { continue; }
        char head[64];
        for q in 0..64 { head[q] = 0; }
        i64 n = Sys::read(fd, @head, 63);
        Sys::close(fd);
        if n < start.len { continue; }
        String first = (char^)@head;
        if !first.starts_with(start) { continue; }
        switch Fs::read_text(path) {
            Result::Ok(t): { String moved = t.replace(built, real); Result<i64, Error> w = Fs::write_bytes(path, moved); if !w.is_ok() { err("cnf: cannot change " + path + "\n"); } }
            Result::Err(e): { }
        }
    }
}

bool g_pkg_quiet_missing;       // true while cnf install asks the package list as its second try: the caller says the one error

bool g_pkg_child;               // true in a child of the parallel install (pkg_install_all): one package, no dependencies, no lines, no spinner

// a package and what it needs, installed at the same time: see pkg_install_all
i64 pkg_install(String index, String name, i64 depth) {
    if pkg_installed(name) { return 0; }
    if depth == 0 && !g_pkg_child {
        String[] one = arr(1);
        one.push(name + "");
        return pkg_install_all(index, one);
    }
    if depth > 20 { err("cnf: the dependencies of " + name + " go too deep\n"); return 1; }
    String line = pkg_entry(index, name);
    if line.len == 0 { if !g_pkg_quiet_missing { err("cnf: there is nothing called " + name + " (cnf search WORD)\n"); } return 1; }
    String[] f = line.split("|");
    String[] deps = f[3].split(",");
    for i in 0..deps.len {
        if deps[i].len > 0 && !g_pkg_child {
            if pkg_install(index, deps[i] + "", depth + 1) != 0 { return 1; }
        }
    }
    String root = pkg_root();
    make_dir(pkg_state());
    String tmp = root + "/.pkg-" + name + ".tar.gz";
    String words = "";
    if f.len >= 6 { words = size_words(f[4].to_int(), f[5].to_int()); }
    if words.len > 0 { words = "  (" + words + ")"; }
    if !g_pkg_child { jout << "cnf: " << name << " " << f[0] << words << "\n"; }
    if !download(f[1], tmp, true) { err("cnf: cannot download " + name + "\n"); return 1; }
    switch Sha256::file(tmp) {
        Result::Ok(h): {
            if h != f[2] {
                Fs::remove(tmp);
                err("cnf: the checksum of " + name + " does not match the index, nothing was installed\n");
                return 1;
            }
        }
        Result::Err(e): { err("cnf: cannot check " + name + ": " + e.message + "\n"); return 1; }
    }
    tar_names = "";
    tar_record = true;
    if !g_pkg_child { Busy::start("unpacking " + name); }
    bool ok = untar(tmp, root);
    if !g_pkg_child { Busy::done(); }
    tar_record = false;
    Fs::remove(tmp);
    if !ok { err("cnf: cannot unpack " + name + "\n"); return 1; }
    relocate_scripts(root, tar_names);
    String list = f[0] + "\n" + tar_names;
    Result<i64, Error> wr = Fs::write_bytes(pkg_state() + "/" + name + ".list", list);
    if !wr.is_ok() { err("cnf: cannot write the list of " + name + "\n"); return 1; }
    return 0;
}

i64 pkg_remove(String name) {
    String lp = pkg_state() + "/" + name + ".list";
    String listed = pkg_read(lp);
    if listed.len == 0 { err("cnf: " + name + " is not installed\n"); return 1; }
    String[] lines = listed.split("\n");
    String root = pkg_root();
    for i in 1..lines.len {
        if lines[i].len > 0 && !lines[i].contains("..") { Sys::unlink((root + "/" + lines[i]).c()); }
    }
    Fs::remove(lp);
    jout << "cnf: removed " << name << "\n";
    return 0;
}

// "NAME  VERSION" of one file of the state folder
String pkg_line(String st, String file) {
    String pname = file.slice(0, file.len - 5) + "";
    String body = pkg_read(st + "/" + file);
    String v = "";
    for k in 0..body.len { if body[k] == '\n' { break; } v.push(body[k]); }
    return pname + "  " + v;
}

i64 pkg_list() {
    String st = pkg_state();
    if !Dir::exists(st) { return 0; }
    switch Dir::list(st) {
        Result::Ok(names): {
            String[] mine = arr(names.len + 1);                          // copies first: reading a file must not touch the names
            for i in 0..names.len { if names[i].ends_with(".list") { mine.push(names[i] + ""); } }
            sort_az(mine);
            for i in 0..mine.len { jout << pkg_line(st, mine[i] + "") << "\n"; }
        }
        Result::Err(e): { }
    }
    return 0;
}

// ---- the guess of a word (owner 2026-12-14: make it exact). The cost of the way from the typed word to a name, case ignored, in tenths of a change:
//   a letter that is next to the right one on the keyboard costs 5 (a slip of the finger), two letters swapped cost 10 (one change, not two),
//   any other change costs 10. A name that STARTS with the word wins (a half-typed word): its cost is the size of the rest, kept small.
//   A word of 1-2 letters is only taken as the start of a name (a short word is too easy to match by chance).
String key_rows() { return "qwertyuiop asdfghjkl zxcvbnm"; }

bool keys_next(char x, char y) {
    String rows = key_rows();
    String[] r = rows.split(" ");
    for i in 0..r.len {
        for p in 0..r[i].len {
            if r[i][p] != x { continue; }
            if p > 0 && r[i][p - 1] == y { return true; }
            if p + 1 < r[i].len && r[i][p + 1] == y { return true; }
            for d in 0..2 {
                i64 k = i + 1;
                if d == 1 { k = i - 1; }
                if k < 0 || k >= r.len { continue; }
                for q in 0..r[k].len { if r[k][q] == y && (q == p || q == p - 1 || q == p + 1) { return true; } }
            }
        }
    }
    return false;
}

i64 sub_cost(char x, char y) {
    if x == y { return 0; }
    if keys_next(x, y) { return 5; }
    return 10;
}

// the cost (tenths of a change) to turn a0 into b0, with swaps of two letters (Damerau) and the slips of the keyboard
i64 edit_dist10(String a0, String b0) {
    String a = a0.lower();
    String b = b0.lower();
    i64 n = a.len;
    i64 m = b.len;
    i64[] d = arr((n + 1) * (m + 1));
    for i in 0..(n + 1) * (m + 1) { d.push(0); }
    for i in 0..n + 1 { d[i * (m + 1)] = i * 10; }
    for j in 0..m + 1 { d[j] = j * 10; }
    for i in 1..n + 1 {
        for j in 1..m + 1 {
            i64 best = d[(i - 1) * (m + 1) + (j - 1)] + sub_cost(a[i - 1], b[j - 1]);
            i64 del = d[(i - 1) * (m + 1) + j] + 10;
            if del < best { best = del; }
            i64 ins = d[i * (m + 1) + (j - 1)] + 10;
            if ins < best { best = ins; }
            if i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1] {
                i64 sw = d[(i - 2) * (m + 1) + (j - 2)] + 10;
                if sw < best { best = sw; }
            }
            d[i * (m + 1) + j] = best;
        }
    }
    return d[n * (m + 1) + m];
}

// the number of changes (whole): kept for the callers that count in changes
i64 edit_dist(String a0, String b0) { return (edit_dist10(a0, b0) + 9) / 10; }

// the score of a name for the typed word: lower is better; 1000 = not a guess
i64 guess_cost(String word, String nm) {
    String w = word.lower();
    String n = nm.lower();
    if w == n { return 0; }
    if n.starts_with(w) && w.len >= 2 { return 2 + (n.len - w.len); }      // inst -> install: a half-typed word
    if w.len <= 2 { return 1000; }
    i64 c = edit_dist10(w, n);
    i64 limit = 10;                                                         // 4 letters or less: one change
    if w.len >= 5 { limit = 20; }
    if w.len >= 8 { limit = 30; }
    if c <= limit { return 100 + c; }
    if n.len >= 4 && (n.contains(w) || w.contains(n)) && w.len >= 3 { return 300 + (n.len - w.len); }
    return 1000;
}

// up to three names that fit the word, the best first, as "a, b, c"; "" when none. The extra list (a sort of the names used most) comes first on a tie.
String near_names(String word, String[] names) {
    String[] pick = arr(4);
    i64[] cost = arr(4);
    for i in 0..names.len {
        String nm = names[i] + "";
        if nm.len == 0 { continue; }
        i64 c = guess_cost(word, nm);
        if c >= 1000 { continue; }
        i64 at = pick.len;
        while at > 0 && cost[at - 1] > c { at -= 1; }
        pick.push("");
        cost.push(0);
        i64 k = pick.len - 1;
        while k > at { pick[k] = pick[k - 1]; cost[k] = cost[k - 1]; k -= 1; }
        pick[at] = nm;
        cost[at] = c;
    }
    String r = "";
    i64 shown = 0;
    for i in 0..pick.len {
        if shown >= 3 { break; }
        if shown > 0 && cost[i] - cost[0] > 20 { break; }               // a name much worse than the best is not named
        if shown > 0 { r = r + ", "; }
        r = r + pick[i];
        shown += 1;
    }
    return r;
}

// "  2.0 MB (7.0 MB on the disk)" after the version in a list, "" when the index has no size
String size_note(i64 sz, i64 up) {
    if sz <= 0 { return ""; }
    String s = "  " + human_size(sz);
    if up > 0 { s = s + " (" + human_size(up) + " on the disk)"; }
    return s;
}

i64 pkg_search(String index, String word) {
    Result<JsonDoc, Error> pj = Json::parse(index);
    switch pj {
        Result::Ok(d): {
            i64 found = 0;
            String[] all = arr(16);
            String[] shown = arr(16);
            for i in 0..d.len(0) {
                i64 e = d.at(0, i);
                i64 nn = d.get(e, "name");
                i64 vn = d.get(e, "version");
                if nn >= 0 && vn >= 0 {
                    String nm = d.text(nn);
                    all.push(nm + "");
                    i64 szn = d.get(e, "size");
                    i64 upn = d.get(e, "unpacked");
                    i64 sz = 0;
                    i64 up = 0;
                    if szn >= 0 { sz = d.integer(szn); }
                    if upn >= 0 { up = d.integer(upn); }
                    if word.len == 0 || nm.contains(word) { shown.push(nm + "  " + d.text(vn) + size_note(sz, up)); found += 1; }
                }
            }
            sort_az(shown);
            for i in 0..shown.len { jout << shown[i] << "\n"; }
            if found == 0 && word.len > 0 {
                jout << "cnf: nothing matches '" << word << "'";
                String near = near_names(word, all);
                if near.len > 0 { jout << "; did you mean: " << near; }
                jout << "\n";
            }
        }
        Result::Err(e): { err("cnf: the package index is not valid JSON\n"); return 1; }
    }
    return 0;
}

// the same list as pkg_search, with a mark on what is installed
void pkg_search_marked(String index, String word) {
    Result<JsonDoc, Error> pj = Json::parse(index);
    switch pj {
        Result::Ok(d): {
            String[] shown = arr(16);
            for i in 0..d.len(0) {
                i64 e = d.at(0, i);
                i64 nn = d.get(e, "name");
                i64 vn = d.get(e, "version");
                if nn >= 0 && vn >= 0 {
                    String nm = d.text(nn);
                    if word.len > 0 && !nm.contains(word) { continue; }
                    String mark = "";
                    if pkg_installed(nm + "") { mark = "  [installed]"; }
                    i64 szn = d.get(e, "size");
                    i64 upn = d.get(e, "unpacked");
                    i64 sz = 0;
                    i64 up = 0;
                    if szn >= 0 { sz = d.integer(szn); }
                    if upn >= 0 { up = d.integer(upn); }
                    shown.push(nm + "  " + d.text(vn) + size_note(sz, up) + mark);
                }
            }
            sort_az(shown);
            for i in 0..shown.len { jout << "  " << shown[i] << "\n"; }
        }
        Result::Err(e): { }
    }
}

// the installed packages that have another version in the index: removed and installed again (dry: only shown)
i64 pkg_update(String index, bool dry, bool quiet, String[] only) {
    String st = pkg_state();
    if !Dir::exists(st) { if !quiet { jout << "no packages installed\n"; } return 0; }
    String[] mine = arr(8);
    switch Dir::list(st) {
        Result::Ok(names): { for i in 0..names.len { if names[i].ends_with(".list") { mine.push(names[i] + ""); } } }
        Result::Err(e): { }
    }
    i64 shown = 0;
    i64 rc = 0;
    String[] todo = arr(8);
    bool dbg = env_or("EX_DEBUG", "") == "1";                     // EX_DEBUG=1: each package that is looked at is said (to find a crash)
    for i in 0..mine.len {
        if dbg { jerr << "[cnf] package file " << mine[i] << "\n"; }
        String line = pkg_line(st, mine[i] + "");
        String[] pv = line.split("  ");
        if pv.len < 2 { if dbg { jerr << "[cnf]   no version in " << mine[i] << "\n"; } continue; }
        String name = pv[0] + "";
        String have = pv[1] + "";
        if dbg { jerr << "[cnf]   " << name << " is " << have << "; looking in the index\n"; }
        String[] f = pkg_entry(index, name).split("|");
        if f.len < 1 { continue; }
        String want = f[0] + "";
        if dbg { jerr << "[cnf]   the index has " << want << "\n"; }
        bool asked = only.len == 0;
        for k in 0..only.len { if only[k] == name { asked = true; } }
        if !asked { continue; }
        if want.len == 0 || want == have { if only.len > 0 { jout << name << " is up to date\n"; shown += 1; } continue; }
        jout << name << ": " << have << " -> " << want << "\n";
        shown += 1;
        todo.push(name + "");
    }
    for k in 0..only.len { if !pkg_installed(only[k]) { jout << only[k] << " is not installed (cnf install " << only[k] << ")\n"; shown += 1; } }
    if !dry && todo.len > 0 {
        if !person_agrees("install " + list_text(todo) + "?") { jout << "nothing was changed\n"; return 0; }
        String[] up_urls = arr(8);                                // the new archives come together first (the scene combo)
        String[] up_labels = arr(8);
        for k in 0..todo.len {
            String[] uf = pkg_entry(index, todo[k] + "").split("|");
            if uf.len >= 2 { up_urls.push(uf[1] + ""); up_labels.push(todo[k] + ""); }
        }
        prefetch(up_urls, up_labels, default_bin_dir());
        for k in 0..todo.len {
            if pkg_remove(todo[k]) != 0 { rc = 1; continue; }
            if pkg_install(index, todo[k], 0) != 0 { rc = 1; }
        }
    }
    if shown == 0 && !quiet { jout << "the packages are up to date\n"; }
    return rc;
}

// cnf pkg install NAME... | remove NAME... | list | search [WORD]
i64 cmd_pkg(String[] a) {
    if a.len < 3 { err("usage: cnf pkg install NAME | remove NAME | update [-n] | list | search [WORD]\n"); return 1; }
    String sub = a[2] + "";
    // cnf update asks quietly: with no package installed there is nothing to update, so the index is not even fetched
    String statedir = pkg_state();
    bool quiet_ask = sub == "update" && a[a.len - 1] == "--quiet";
    if quiet_ask && !Dir::exists(statedir) { return 0; }
    if sub == "list" {                                         // what is installed, then what can be installed
        i64 lrc = pkg_list();
        String lindex = pkg_fetch_index();
        if lindex.len == 0 { return 1; }
        jout << "\navailable (cnf install NAME):\n";
        pkg_search(lindex, "");
        return lrc;
    }
    if sub == "remove" && a.len >= 4 {
        for i in 3..a.len { if pkg_remove(a[i] + "") != 0 { return 1; } }
        return 0;
    }
    if sub == "install" || sub == "search" || sub == "update" {
        String index = pkg_fetch_index();
        if index.len == 0 { return 1; }
        if sub == "search" {
            String w = "";
            if a.len >= 4 { w = a[3] + ""; }
            return pkg_search(index, w);
        }
        if sub == "update" {
            bool dry = false;
            bool quiet = false;
            String[] only = arr(4);
            for i in 3..a.len { if a[i] == "-n" { dry = true; } else if a[i] == "--quiet" { quiet = true; } else { only.push(a[i] + ""); } }
            return pkg_update(index, dry, quiet, only);
        }
        if a.len < 4 { err("usage: cnf pkg install NAME\n"); return 1; }
        String[] fresh = arr(4);
        for i in 3..a.len { if !pkg_installed(a[i]) { fresh.push(a[i] + ""); } }
        if fresh.len > 0 {
            String question = "install " + list_text(fresh) + " (and what it needs)?";
            if !person_agrees(question) { jout << "nothing was installed\n"; return 0; }
        }
        bool agreed_before = g_agreed;
        g_agreed = true;
        String[] wants = arr(4);
        for i in 3..a.len { if !pkg_installed(a[i]) { wants.push(a[i] + ""); } }
        if wants.len > 0 {
            i64 prc = pkg_install_all(index, wants);                // all of them and what they need, at the same time (owner: "clang, all of it, in parallel")
            g_agreed = agreed_before;
            return prc;
        }
        for i in 3..a.len {
            String want = a[i] + "";
            if pkg_installed(want) { jout << "cnf: " << pkg_line(statedir, want + ".list") << " is installed already (cnf unstall " << want << " takes it away)\n"; continue; }
            if pkg_entry(index, want).len == 0 && tool_listed(want) {                  // a tool asked for as a package
                jout << "cnf: " << want << " is a tool, not a package: installing the tool (cnf install " << want << ")\n";
                String[] tw = arr(4);
                tw.push("jc");
                tw.push("install");
                tw.push(want + "");
                if cmd_tool(tw, 1) != 0 { return 1; }
                continue;
            }
            if pkg_install(index, want, 0) != 0 { return 1; }
        }
        g_agreed = agreed_before;
        return 0;
    }
    err("usage: cnf pkg install NAME | remove NAME | update [-n] | list | search [WORD]\n");
    return 1;
}
