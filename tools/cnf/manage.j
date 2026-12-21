// manage.j: the tools and the libraries: the lists, the newest versions, install with a SHA-256 check, update, remove. (jc uses it: it was part of jget before jget 1.0.0.)
String lib_dir() {
    switch Env::get("JGET_LIB") {
        Option::Some(d): return d;
        Option::None: { }
    }
    switch Env::get("HOME") {
        Option::Some(h): return h + "/.j2k/Library";
        Option::None: return "./Library";
    }
    return "./Library";
}

String default_index() { return "https://raw.githubusercontent.com/C2k-studio/Jcmp-libs/main/index.txt"; }

// the addresses of the index, in the order to try
String[] index_addresses() {
    String spec = default_index();
    switch Env::get("JGET_INDEX") {
        Option::Some(u): { if u.trim().len > 0 { spec = u; } }
        Option::None: { }
    }
    String[] all = spec.split(" ");
    String[] r = arr(0);
    for i in 0..all.len {
        String a = all[i].trim();
        if a.len > 0 { r.push(a); }
    }
    return r;
}

// the text of the index, from the first address that works
String fetch_index(String dir) {
    String[] where = index_addresses();
    String tmp = dir + "/.index.tmp";
    for i in 0..where.len {
        if download_one(where[i], tmp, true) {
            switch Fs::read_text(tmp) {
                Result::Ok(t): { Fs::remove(tmp); return t; }
                Result::Err(e): { err("cnf: cannot read the index: " + e.message + "\n"); }
            }
        }
    }
    err("cnf: the index of libraries could not be fetched; set JGET_INDEX to the address (or the path) of an index\n");
    return "";
}

// the line of the index for `name`, split in four; an empty list when there is none
String[] find_entry(String index, String name) {
    String[] lines = index.split("\n");
    for i in 0..lines.len {
        String line = lines[i].trim();
        if line.len == 0 || line.starts_with("#") { continue; }
        String[] w = line.split(" ");
        if w.len >= 4 && w[0] == name { return w; }
    }
    String[] none = arr(0);
    return none;
}

// the libraries that come with the compiler (its folder Library): #import <name> needs no install
bool builtin_name(String n) {
    String[] b = "stdlib std core number text files system time data crypto net math cpu vector matrix".split(" ");
    for i in 0..b.len {
        if b[i] == n { return true; }
    }
    return false;
}

// the libraries that the installed library imports (#import <name>) and that are not here yet are installed too
void install_deps(String path, String dir) {
    switch Fs::read_text(path) {
        Result::Ok(t): {
            String[] ls = t.split("\n");
            for i in 0..ls.len {
                String line = ls[i];
                if !line.starts_with("#import <") { continue; }
                String dep = line.slice(9, line.len);
                i64 close = dep.find(">");
                if close < 0 { continue; }
                dep = dep.slice(0, close);
                if builtin_name(dep) || dep == "gfx" || dep == "simd" { continue; }
                if Fs::exists(dir + "/" + dep + ".j") { continue; }
                jout << "needs " << dep << ": installing it too" << nl;
                cmd_install(dep);
            }
        }
        Result::Err(er): { }
    }
}

i64 cmd_install(String name) {
    if name == "gfx" {
        // the graphics library is made of canvas and screen
        i64 a = cmd_install("canvas");
        i64 b = cmd_install("screen");
        if a != 0 { return a; }
        return b;
    }
    if builtin_name(name) {
        jout << name << " is part of the standard library (installed with the compiler): write  #import <" << name << ">  in your program; nothing to install" << nl;
        return 0;
    }
    if !name_ok(name) {
        err("cnf: '" + name + "' is not a library name (letters, digits and _ only)\n");
        return 1;
    }
    String dir = lib_dir();
    if !make_dir(dir) { return 1; }
    String index = fetch_index(dir);
    if index.len == 0 { return 1; }
    String[] e = find_entry(index, name);
    if e.len < 4 {
        err("cnf: the index has no library named '" + name + "' (try: jex lib list)\n");
        return 1;
    }
    String tmp = dir + "/." + name + ".tmp";
    if !download(e[2], tmp, g_quiet == 1) { return 1; }
    switch Sha256::file(tmp) {
        Result::Ok(h): {
            if h != e[3] {
                Fs::remove(tmp);
                err("cnf: the checksum of " + name + " does not match the index, nothing was installed\n");
                err("  index: " + e[3] + "\n");
                err("  file : " + h + "\n");
                return 1;
            }
        }
        Result::Err(er): {
            err("cnf: cannot check the file: " + er.message + "\n");
            return 1;
        }
    }
    String target = dir + "/" + name + ".j";
    switch Fs::rename(tmp, target) {
        Result::Ok(x): { jout << "installed " << shown_name(name) << " " << e[1] << nl; install_deps(target, dir); return 0; }
        Result::Err(er): { err("cnf: cannot install: " + er.message + "\n"); return 1; }
    }
    return 1;
}

i64 cmd_remove(String name) {
    if !name_ok(name) {
        err("cnf: '" + name + "' is not a library name\n");
        return 1;
    }
    String target = lib_dir() + "/" + name + ".j";
    if !Fs::exists(target) {
        err("cnf: " + name + " is not installed\n");
        return 1;
    }
    switch Fs::remove(target) {
        Result::Ok(x): { jout << "removed " << name << nl; return 0; }
        Result::Err(er): { err("cnf: cannot remove: " + er.message + "\n"); return 1; }
    }
    return 1;
}

i64 cmd_list() {
    String dir = lib_dir();
    if !make_dir(dir) { return 1; }
    String index = fetch_index(dir);
    if index.len == 0 { return 1; }
    String[] lines = index.split("\n");
    for i in 0..lines.len {
        String line = lines[i].trim();
        if line.len == 0 || line.starts_with("#") { continue; }
        String[] w = line.split(" ");
        if w.len < 4 { continue; }
        String mark = " ";
        if Fs::exists(dir + "/" + w[0] + ".j") { mark = "*"; }
        jout << mark << " " << w[0] << " " << w[1] << nl;
    }
    return 0;
}

i64 cmd_installed() {
    String dir = lib_dir();
    switch Dir::list(dir) {
        Result::Ok(names): {
            for i in 0..names.len {
                if names[i].ends_with(".j") && !names[i].starts_with(".") {
                    jout << names[i].slice(0, names[i].len - 2) << nl;
                }
            }
            return 0;
        }
        Result::Err(er): { jout << "(no libraries installed)" << nl; return 0; }
    }
    return 0;
}

// cnf tools | cnf install NAME ... : the tools of cnf-pkg (jsh, jbox, coderin, makej ...), put next to ex, checked with their SHA-256
// where the files of cnf-pkg are: the repository (raw) and the releases; JCMPTOOLS_RAW and JCMPTOOLS_DL name others (a mirror, the tests)
// the tool that was called jc is ex; the registry keeps jc (the same program) so that old copies find their update
String shown_name(String n) {
    if n == "jc" { return "jc (the old name of cnf)"; }
    return n;
}

String tools_raw() {
    switch Env::get("JCMPTOOLS_RAW") { Option::Some(v): { if v.len > 0 { return v; } } Option::None: { } }
    return "https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main";
}

String tools_dl() {
    switch Env::get("JCMPTOOLS_DL") { Option::Some(v): { if v.len > 0 { return v; } } Option::None: { } }
    return "https://github.com/C2k-studio/cnf-pkg/releases/download";
}

// ---- cnf update / unstall
// is version a newer than version b (numbers with dots; 2026.10.21 and 3.14.0.3 work too)
bool tool_ver_newer(String a, String b) {
    String[] x = a.split(".");
    String[] y = b.split(".");
    i64 n = x.len;
    if y.len > n { n = y.len; }
    for i in 0..n {
        i64 p = 0;
        i64 q = 0;
        if i < x.len { p = x[i].to_int(); }
        if i < y.len { q = y[i].to_int(); }
        if p > q { return true; }
        if p < q { return false; }
    }
    return false;
}

// does the file jbox still behave as jbox? (an older ex let a package write over it through its link "clear")
bool jbox_broken(String dir) {
    String[] va = arr(6);
    va.push("-c"); va.push("exec \"$0\" --version 2>/dev/null </dev/null"); va.push(dir + "/jbox");
    switch Proc::output("sh", va) {
        Result::Ok(t): { String s = t.trim(); return !s.starts_with("jbox "); }
        Result::Err(e): { }
    }
    return false;
}

// the version of an installed tool: the marker .NAME.version that ex wrote, else what NAME --version says; "" when it is not installed
String tool_installed_version(String dir, String name) {
    if !Fs::exists(dir + "/" + name) { return ""; }
    if name == "jbox" && jbox_broken(dir) { return "0"; }          // another program was written over it: cnf update puts it back
    String marker = dir + "/." + name + ".version";
    if Fs::exists(marker) {
        switch Fs::read_text(marker) {
            Result::Ok(t): { if t.trim().len > 0 { return t.trim() + ""; } }
            Result::Err(e): { }
        }
    }
    // the program says its version: its own text must never reach the screen (a tool that prints to the error output, "CANNOT LINK EXECUTABLE", a usage page) while a picture is drawn
    String[] va = arr(6);
    va.push("-c"); va.push("exec \"$0\" --version 2>/dev/null </dev/null"); va.push(dir + "/" + name);
    switch Proc::output("sh", va) {
        Result::Ok(t): {
            String[] w = t.trim().split(" ");
            if w.len >= 2 && (w[0] == name || (name == "jc" && w[0] == "cnf")) { return w[1] + ""; }
        }
        Result::Err(e): { }
    }
    return "unknown";
}

// a web address that the cache of GitHub cannot answer with an old file (a made up question on the end); not for file:// addresses
String bust(String url) {
    if url.starts_with("http") { return url + "?t=" + stg(Time::now_ms()); }
    return url;
}

String g_versions_text;                      // versions.txt, fetched once in a run
bool g_versions_loaded;

// the newest versions of all the tools in one request (versions.txt: lines  NAME VERSION)
String tool_versions_text(String dir) {
    String f = dir + "/.versions.txt";
    if !download(bust(tools_raw() + "/versions.txt"), f, true) { return ""; }
    String t = "";
    switch Fs::read_text(f) {
        Result::Ok(x): { t = x; }
        Result::Err(e): { }
    }
    Fs::remove(f);
    return t;
}

// ---- the repository of the tool itself (owner, 2026-12-21: "cnf pulls a tool from the repository of its owner, and when it updates it looks at that repository
// whether a release is there"). sources.txt of cnf-pkg: lines  NAME OWNER/REPO [TAG]  (TAG holds {V} for the version; the default is v{V}). A repository that is
// not in the list can be named for one run: cnf install NAME --repo OWNER/REPO. The newest release is read from the feed of the repository (releases.atom: no
// API, no token, no rate limit). A tool without a line, or a repository that cannot be read: the releases of cnf-pkg, as before.
String g_sources_text;
bool g_sources_loaded;
String g_repo_seen;                          // "name=version=repo=tag" lines: what was read from the repositories in this run
String g_repo_force;                         // --repo OWNER/REPO: the repository for the tool named on the line
String tool_sources_text(String dir) {
    if g_sources_loaded { return g_sources_text; }
    g_sources_loaded = true;
    String f = dir + "/.sources.txt";
    g_sources_text = "";
    g_mute = true; g_last_err = "";                                   // a repository without the list: everything comes from the releases of cnf-pkg, nothing to say
    bool got_src = download(bust(tools_raw() + "/sources.txt"), f, true);
    g_mute = false;
    if !got_src { return ""; }
    switch Fs::read_text(f) {
        Result::Ok(x): { g_sources_text = x; }
        Result::Err(e): { }
    }
    Fs::remove(f);
    return g_sources_text;
}

// "OWNER/REPO TAG" of a tool, or "" when it has no repository of its own
String tool_source(String dir, String name) {
    if g_repo_force.len > 0 {
        String ft = repo_declared_tag(dir, g_repo_force, name);
        if ft.len == 0 { ft = "v{{V}}"; }
        return g_repo_force + " " + ft;
    }
    String[] ls = tool_sources_text(dir).split("\n");
    for i in 0..ls.len {
        String[] w = ls[i].trim().split(" ");
        if w.len >= 2 && w[0] == name && w[1].len > 0 && w[0][0] != '#' {
            String tag = "";
            if w.len >= 3 && w[2].len > 0 { tag = w[2] + ""; }
            else { tag = repo_declared_tag(dir, w[1] + "", name); }
            if tag.len == 0 { tag = "v{{V}}"; }
            return w[1] + " " + tag;
        }
    }
    return "";
}

// a repository can say it itself: the file cnf-package.txt in its root, lines  NAME TAG  (TAG holds {{V}}); "" when it has no such file or no line for the tool
String repo_declared_tag(String dir, String repo, String name) {
    String f = dir + "/." + name + ".declared";
    g_mute = true; g_last_err = "";                                   // no file is not an error: the tag is then v{{V}}
    bool got_decl = download(bust("https://raw.githubusercontent.com/" + repo + "/main/cnf-package.txt"), f, true);
    g_mute = false;
    if !got_decl { return ""; }
    String tag = "";
    switch Fs::read_text(f) {
        Result::Ok(t): {
            String[] ls = t.split("\n");
            for i in 0..ls.len {
                String[] w = ls[i].trim().split(" ");
                if w.len >= 2 && w[0] == name && tag.len == 0 { tag = w[1] + ""; }
            }
        }
        Result::Err(e): { }
    }
    Fs::remove(f);
    return tag;
}

// the newest version in the feed of the repository whose tag fits the pattern ("" when it cannot be read or none fits)
String repo_latest(String dir, String name, String src) {
    String[] sp = src.split(" ");
    if sp.len < 2 { return ""; }
    String mark = name + " " + src + "=";
    String[] seen = g_repo_seen.split("\n");
    for i in 0..seen.len { if seen[i].starts_with(mark) { return seen[i].slice(mark.len, seen[i].len) + ""; } }
    String f = dir + "/." + name + ".atom";
    if !download(bust("https://github.com/" + sp[0] + "/releases.atom"), f, true) { return ""; }
    String feed = "";
    switch Fs::read_text(f) {
        Result::Ok(x): { feed = x; }
        Result::Err(e): { }
    }
    Fs::remove(f);
    String pre = sp[1];
    String post = "";
    i64 at = sp[1].find("{{V}}");
    if at >= 0 { pre = sp[1].slice(0, at) + ""; post = sp[1].slice(at + 3, sp[1].len) + ""; }
    String ver = "";
    String key = "/releases/tag/";
    i64 from = 0;
    while ver.len == 0 {
        String rest = feed.slice(from, feed.len) + "";
        i64 k = rest.find(key);
        if k < 0 { break; }
        i64 b = from + k + key.len;
        i64 e = b;
        while e < feed.len && feed[e] != '"' && feed[e] != '<' && feed[e] != ' ' { e += 1; }
        String tag = feed.slice(b, e) + "";
        from = e;
        if tag.starts_with(pre) && tag.ends_with(post) && tag.len > pre.len + post.len { ver = tag.slice(pre.len, tag.len - post.len) + ""; }
    }
    g_repo_seen = g_repo_seen + mark + ver + "\n";
    return ver;
}

// the address of the files of a release of the repository
String repo_base(String src, String ver) {
    String[] sp = src.split(" ");
    String tag = sp[1].replace("{{V}}", ver);
    return "https://github.com/" + sp[0] + "/releases/download/" + tag;
}

String tool_latest(String vtext, String name) {
    String[] ls = vtext.split("\n");
    for i in 0..ls.len {
        String[] w = ls[i].trim().split(" ");
        if w.len >= 2 && w[0] == name { return w[1] + ""; }
    }
    return "";
}

// cnf install unstall NAME ...: the program of a tool and the files that came with it
i64 tool_unstall(String[] av, i64 at, String dir) {
    i64 rc = 0;
    for k in at..av.len {
        String name = av[k];
        if name == "cnf" { err("cnf: " + name + " stays: cnf uses it (delete the file by hand if you want to)\n"); rc = 1; continue; }
        if name == "jsh" { err("cnf: jsh is the shell: it stays (cnf update brings it up to date)\n"); rc = 1; continue; }
        if !Fs::exists(dir + "/" + name) {
            if pkg_installed(name + "") { if pkg_remove(name + "") != 0 { rc = 1; } continue; }          // a package: the same words remove it
            err("cnf: " + name + " is not installed here\n"); rc = 1; continue;
        }
        String[] extra = arr(4);
        if name == "python" { extra.push("python3"); extra.push("pip"); extra.push("pip3"); extra.push("python-android"); }
        else if name == "xtorch" { extra.push("xr"); extra.push("xaiorin"); }
        else if name == "yt-dlp" { extra.push("yt-dlp.pyz"); }
        else if name == "jvp4" { extra.push("jvp4-audio"); }
        else if name == "jexcmp" { extra.push("Library"); extra.push("coderin-extensions"); extra.push("jexc"); extra.push("jcmp"); extra.push(".jcmp.version"); }
        for i in 0..extra.len { if Fs::exists(dir + "/" + extra[i]) { remove_tree(dir + "/" + extra[i]); } }
        remove_tree(dir + "/" + name);
        Fs::remove(dir + "/." + name + ".version");
        history_add(dir, "unstall", name, "", "");
        jout << "removed " << name << nl;
        unstall_roots(name + "");
    }
    return rc;
}

// the roots of a tool: its settings, data and cache in the places of the standard (~/.config/NAME, ~/.local/share/NAME, ~/.cache/NAME) go with it.
// Asked first at a terminal; -y deletes without asking; with no terminal and no -y they stay.
// the places in the home folder that hold data of a tool that cannot be made again (a name in the home folder, without the first /)
String[] precious_roots(String name) {
    String[] r = arr(4);
    if name == "authcli" { r.push(".authcli"); r.push(".authj"); }
    if name == "authj" { r.push(".authj"); }
    return r;
}

void unstall_roots(String name) {
    String home = env_or("HOME", "");
    if home.len == 0 || name.len == 0 || name.contains("/") { return; }
    String[] places = arr(4);
    String[] here = arr(4);
    places.push(home + "/.config/" + name);
    places.push(home + "/.local/share/" + name);
    places.push(home + "/.cache/" + name);
    for i in 0..places.len { if Fs::exists(places[i] + "") { here.push(places[i] + ""); } }
    // the data that cannot be made again (the vault of keys of authcli, owner 2026-12-20: "unstall does not ask to delete its memory"): asked ALWAYS at a terminal, and -y does not delete it
    String[] precious = arr(4);
    String[] extra = precious_roots(name + "");
    for i in 0..extra.len { String ex = home + "/" + extra[i]; if Fs::exists(ex) { here.push(ex); precious.push(ex); } }
    if here.len == 0 { return; }
    bool yes = g_yes;
    if yes && precious.len > 0 {
        yes = false;
        if Sys::isatty(0) == 0 {
            jout << name << ": -y does not delete what cannot be made again:" << nl;
            for i in 0..precious.len { jout << "  " << precious[i] << nl; }
            jout << "delete it too? the keys in it are lost [y/n] ";
            String pa = Input::line().trim();
            yes = pa == "y" || pa == "Y" || pa == "yes";
        } else { jout << name << ": kept " << precious[0] << " (it cannot be made again; run cnf unstall " << name << " at a terminal to delete it)" << nl; }
        if yes { for i in 0..here.len { remove_tree(here[i] + ""); } jout << "removed the settings and data of " << name << nl; }
        else { for i in 0..here.len { bool keep = false; for k in 0..precious.len { if precious[k] == here[i] { keep = true; } } if !keep { remove_tree(here[i] + ""); } } jout << "kept the data that cannot be made again" << nl; }
        return;
    }
    if !yes {
        if Sys::isatty(0) != 0 { jout << name << ": its settings and data stay (cnf unstall -y " << name << " deletes them too):" << nl; for i in 0..here.len { jout << "  " << here[i] << nl; } return; }
        jout << name << " also has settings and data:" << nl;
        for i in 0..here.len { jout << "  " << here[i] << nl; }
        if precious.len > 0 { jout << "(the keys in " << precious[0] << " cannot be made again: they are lost with it)" << nl; }
        jout << "delete them too? [y/n] ";
        String ans = Input::line().trim();
        yes = ans == "y" || ans == "Y" || ans == "yes";
    }
    if yes { for i in 0..here.len { remove_tree(here[i] + ""); } jout << "removed the settings and data of " << name << nl; }
    else { jout << "kept" << nl; }
}

// jsh shows the command that a message proposes in grey at its next prompt (Tab takes it): it is written into the file $JSH_HINT_FILE
void offer_command(String c) {
    switch Env::get("JSH_HINT_FILE") {
        Option::Some(f): { if f.len > 0 { Fs::write_text(f, c + "\n"); } }
        Option::None: { }
    }
}

// cnf install jexcmp: the compiler and then every library of the index (so that  #import <name>  works at once)
i64 install_all_libs() {
    String dir = lib_dir();
    if !make_dir(dir) { return 1; }
    String index = fetch_index(dir);
    if index.len == 0 { return 1; }
    String[] lines = index.split("\n");
    i64 rc = 0;
    i64 n = 0;
    for i in 0..lines.len {
        String line = lines[i].trim();
        if line.len == 0 || line.starts_with("#") { continue; }
        String[] w = line.split(" ");
        if w.len < 4 || w[0] == "example" { continue; }
        String nm = w[0] + "";
        if cmd_install(nm) != 0 { rc = 1; } else { n += 1; }
    }
    jout << "cnf: " << n << " libraries" << nl;
    return rc;
}

// the standard look of a list (docs/STANDARD.md): "  name   description", the description wrapped between words at the width of the screen
// (38 when the output goes to a terminal that does not say), the next lines under the first word of the description; not wrapped in a pipe
void print_item(String name, String desc, i64 namew) {
    i64 cols = Term::cols();
    if cols < 20 { cols = 38; }
    String head = "  " + name;
    while head.len < namew + 2 { head = head + " "; }
    if Sys::isatty(1) != 0 { jout << head << desc << nl; return; }        // (isatty gives 0 for a terminal)
    String pad = "";
    while pad.len < head.len { pad = pad + " "; }
    i64 room = cols - head.len;
    if room < 12 { room = 12; }
    String[] words = desc.split(" ");
    String line = head;
    String cur = "";
    for i in 0..words.len {
        String w = words[i] + "";
        if w.len == 0 { continue; }
        if cur.len > 0 && cur.len + 1 + w.len > room { jout << line << cur << nl; line = pad; cur = ""; }
        if cur.len > 0 { cur = cur + " "; }
        cur = cur + w;
    }
    jout << line << cur << nl;
}

// the compiler and its folder Library are a pair: false when the compiler is here and the Library is not (it is then fetched again)
bool compiler_complete(String dir) {
    return Fs::exists(dir + "/Library/VERSION");
}

// the old name of the compiler: its link (or program) and its mark are taken away, jexcmp stays
void drop_old_compiler(String dir) {
    if Fs::exists(dir + "/jcmp") { Fs::remove(dir + "/jcmp"); }
    if Fs::exists(dir + "/.jcmp.version") { Fs::remove(dir + "/.jcmp.version"); }
}

// is NAME in the list of tools (tools.txt)?
bool tool_listed(String name) {
    String f = default_bin_dir() + "/.tools.look";
    if !download(tools_raw() + "/tools.txt", f, true) { return false; }
    bool found = false;
    switch Fs::read_text(f) {
        Result::Ok(t): {
            String[] ls = t.split("\n");
            for i in 0..ls.len { if ls[i].starts_with(name + "|") { found = true; } }
        }
        Result::Err(e): { }
    }
    Fs::remove(f);
    return found;
}

i64 cmd_tool(String[] av, i64 at) {
    i64 pre_fail = 0;                                               // 1 when a name was neither a tool nor a package (told before anybody is asked)
    if av.len > at + 1 && av[at] == "install" { at += 1; }          // the names start after the word (it was taken for a name)
    String me = self_path();
    if me.len == 0 { err("cnf: cannot find where this program is\n"); return 1; }
    String dir = default_bin_dir();
    i64 slash = 0 - 1;
    for i in 0..me.len { if me[i] == '/' { slash = i; } }
    if slash > 0 { dir = me.slice(0, slash); }                      // the tools go where ex is
    String list = me + ".tools";
    if !download(tools_raw() + "/tools.txt", list, true) { return 1; }
    String text = "";
    switch Fs::read_text(list) {
        Result::Ok(t): { text = t; }
        Result::Err(e): { }
    }
    Fs::remove(list);
    if av.len <= at || av[at] == "list" {
        err("cnf: install list is gone (owner, 2026-12-15): to see everything use  cnf scanup  (installed, the newest, older: the radar looks at each tool)\n      to find a tool use  cnf search WORD  (the same radar looks through the list)\n");
        return 2;
    }
    if av[at] == "unstall" || av[at] == "uninstall" || av[at] == "remove" { return tool_unstall(av, at + 1, dir); }
    // `update` (and the old `all`) = jsh and the installed tools that have a newer version; with -n only the list
    String[] wanted = arr(8);
    bool want_update = false;
    bool dry = false;
    bool all_tools = false;                                    // cnf install --all (-a): every tool of the list that is not here yet
    g_repo_force = "";
    g_repo_seen = "";
    g_sources_text = "";
    g_sources_loaded = false;
    for k in at..av.len { if av[k] == "--repo" && k + 1 < av.len { g_repo_force = av[k + 1] + ""; } }
    for k in at..av.len {
        if av[k] == "update" { want_update = true; }
        else if av[k] == "--repo" || (g_repo_force.len > 0 && av[k] == g_repo_force) { }
        else if av[k] == "all" { err("cnf: \"all\" is not a tool: use the flag   cnf install --all   (or cnf upgrade to bring the installed ones up to date)\n"); return 2; }
        else if av[k] == "--all" || av[k] == "-a" { all_tools = true; }
        else if av[k] == "-n" { dry = true; }
        else if av[k] == "jcmp" { jout << "cnf: the compiler is called jexcmp now" << nl; wanted.push("jexcmp"); }
        else { wanted.push(av[k]); }
    }
    if all_tools {
        String[] ls2 = text.split("\n");
        for i in 0..ls2.len {
            if ls2[i].len == 0 || ls2[i][0] == '#' { continue; }
            String[] p2 = ls2[i].split("|");
            if p2.len < 2 { continue; }
            String tn2 = p2[0] + "";
            String d2 = p2[1] + "";
            if d2.starts_with("Old name") || d2.starts_with("(") || d2.starts_with("Moved to") || tn2 == "cnf" { continue; }        // the old names are not installed again
            if tool_installed_version(dir, tn2).len > 0 { continue; }
            wanted.push(tn2);
        }
        if wanted.len == 0 { jout << "all the tools are installed already" << nl; return 0; }
        jout << "installing " << stg(wanted.len) << " tools: " << list_text(wanted) << nl;
        if !person_agrees("install them all?") { jout << "nothing was installed" << nl; return 0; }
        g_agreed = true;
    }
    String lookfail = "";                                      // tools whose newest version could not be read: told at the very end
    if want_update {
        bool have_new = Fs::exists(dir + "/jexcmp");
        if have_new && !dry { drop_old_compiler(dir); }                                   // the link of the old name, made by an older ex
        String[] only = arr(8);                          // cnf update NAME ... : those and no others
        for k in 0..wanted.len { only.push(wanted[k] + ""); }
        wanted = arr(8);
        for k in 0..only.len {
            if tool_installed_version(dir, only[k]).len == 0 { jout << only[k] << " is not installed (cnf install " << only[k] << ")\n"; }
        }
        String vtext = tool_versions_text(dir);
        String[] tl = text.split("\n");
        i64 shown = 0;
        // jsh first, then the others in the order of the list
        String[] order = arr(16);
        order.push("jsh");
        for i in 0..tl.len {
            if tl[i].len == 0 || tl[i][0] == '#' { continue; }
            String[] parts = tl[i].split("|");
            if parts.len >= 2 && parts[0] != "jsh" && !parts[1].starts_with("(the old name of") { order.push(parts[0] + ""); }
        }
        scan_begin();                                                                          // the radar looks at the tools one by one (library anim: scanup)
        for i in 0..order.len {
            String name = order[i];
            if i % 3 == 0 || order.len < 12 { scan_draw(name + "", i, order.len); }
            if only.len > 0 {
                bool asked = false;
                for k in 0..only.len { if only[k] == name { asked = true; } }
                if !asked { continue; }
                String here = tool_installed_version(dir, name);
                if here.len == 0 { continue; }
            }
            String have = tool_installed_version(dir, name);
            bool repair = name == "jexcmp" && have.len > 0 && !compiler_complete(dir);
            if name == "jexcmp" && have.len == 0 {                                              // the old tool becomes jexcmp
                String old_one = tool_installed_version(dir, "jcmp");
                if old_one.len > 0 { have = "jcmp " + old_one; repair = true; }
            }
            if repair { scan_say("jexcmp: " + have + " -> installed again"); pic_dot(name + "", "y"); wanted.push(name); shown += 1; continue; }
            if have.len == 0 && name != "jsh" { continue; }                                      // not installed: update does not add tools (jsh is the base)
            if have == "unknown" && name != "jsh" { continue; }                                  // a file that ex did not install (no marker, no NAME X.Y.Z): leave it alone
            String lat = tool_latest(vtext, name);
            String srcx = tool_source(dir, name);                                                // the repository of the tool itself, when it has one: look there whether a release is out
            if srcx.len > 0 { String rl = repo_latest(dir, name, srcx); if rl.len > 0 { lat = rl; } }
            if lat.len == 0 {                                                                    // no versions.txt: ask the tool itself
                String lv0 = dir + "/." + name + ".latest";
                g_mute = true; g_last_err = "";
                bool got = download(tools_raw() + "/tools/" + name + "/LATEST", lv0, true);
                g_mute = false;
                if got {
                    switch Fs::read_text(lv0) { Result::Ok(t): { lat = t.trim() + ""; } Result::Err(e): { } }
                    Fs::remove(lv0);
                } else {
                    String why = g_last_err + "";
                    if why.len == 0 { why = "no answer"; }
                    lookfail = lookfail + "  " + name + " (" + why + ")\n";
                }
            }
            if lat.len == 0 { continue; }
            bool newer = have.len == 0 || have == "unknown" || tool_ver_newer(lat, have);
            if !newer { continue; }                                                              // up to date: no dot (no green: green is for what is new)
            String from = have;
            if from.len == 0 { from = "(not installed)"; }
            scan_say(shown_name(name) + ": " + from + " -> " + lat);
            pic_dot(name + "", "y");
            wanted.push(name);
            shown += 1;
        }
        if shown == 0 && g_scan_live {                                                          // nothing to bring: the radar turns twice (2 x 1.6 s), then the list says so
            i64 spin_from = Time::now_ms();
            while Time::now_ms() - spin_from < 3200 { scan_draw("nothing to upgrade", order.len, order.len); }
        }
        if shown == 0 || dry { scan_end(); }
        if shown == 0 { jout << "nothing to upgrade: everything is up to date" << nl; if lookfail.len > 0 { jout << "fail: could not read the newest version of:\n" << lookfail; } return 0; }
        if dry { jout << "(cnf update installs them)" << nl; offer_command("cnf update"); return 0; }
        if !scan_ask("install " + stg(shown) + " update(s)?", shown) { jout << "nothing was changed" << nl; if lookfail.len > 0 { jout << "fail: could not read the newest version of:\n" << lookfail; } return 0; }
    } else if wanted.len > 0 {
        String[] fresh_tools = arr(8);                                   // check first: what is installed already is only told, not fetched again
        for k in 0..wanted.len {
            String wn = wanted[k] + "";
            String have_now = "";
            if wn == "jexcmp" { have_now = tool_installed_version(dir, "jexcmp"); if !compiler_complete(dir) { have_now = ""; } }
            else if pkg_installed(wn) { have_now = "(a program)"; }
            else { have_now = tool_installed_version(dir, wn); }
            if have_now.len > 0 && have_now != "unknown" && wn != "list" {
                jout << wn << " is installed already (" << have_now << "); cnf update " << wn << " for a newer one" << nl;
            } else { fresh_tools.push(wn); }
        }
        if fresh_tools.len == 0 { return 0; }
        // look the names up BEFORE asking: a name that is neither a tool nor a package is told at once, and nobody is asked about it
        String[] listed = text.split("\n");
        String pkg_index_text = "";
        bool pkg_index_read = false;
        String[] known_names = arr(8);
        for k in 0..fresh_tools.len {
            String nm = fresh_tools[k] + "";
            bool found = false;
            for i in 0..listed.len { if listed[i].starts_with(nm + "|") { found = true; } }
            if !found {
                if !pkg_index_read { pkg_index_text = pkg_fetch_index(); pkg_index_read = true; }
                if pkg_index_text.len > 0 { String pe = pkg_entry(pkg_index_text, nm); if pe.len > 0 { found = true; } }
            }
            if found { known_names.push(nm); continue; }
            String[] tn0 = arr(16);
            for i in 0..listed.len { String[] tw0 = listed[i].split("|"); if tw0.len > 0 { tn0.push(tw0[0] + ""); } }
            String near0 = near_names(nm, tn0);
            String hint0 = "";
            if near0.len > 0 {
                hint0 = "; did you mean: " + near0;
                i64 comma0 = near0.find(",");
                String first0 = near0 + "";
                if comma0 >= 0 { first0 = near0.slice(0, comma0); }
                offer_command("cnf install " + first0);
            }
            err("cnf: there is no tool or package '" + nm + "'" + hint0 + " (cnf tools, cnf search WORD)\n");
            pre_fail = 1;
        }
        if known_names.len == 0 { return 1; }
        wanted = known_names;
        // what was found is SHOWN before the question (name and what it is), so nobody answers y to a name that is not what they meant
        pic_init();
        g_pic_list = "";                                                  // the dots of the radar are exactly the tools that will be brought: as many as there are, no more (owner, 2026-12-19)
        for k in 0..wanted.len {
            String desc = "";
            for i in 0..listed.len {
                if listed[i].starts_with(wanted[k] + "|") { String[] dw = listed[i].split("|"); if dw.len > 1 { desc = dw[1] + ""; } }
            }
            if desc.len == 0 { desc = "a package of cnf-pkg"; }
            pic_dot(wanted[k] + "", state_dot(tool_state(wanted[k] + "", desc)));          // green: it can be installed, red: it is broken or obsolete
            jout << "found: " << wanted[k] << " - " << desc << nl;
        }
        String ask_above = "";
        for ai in 0..wanted.len { ask_above = ask_above + "found: " + wanted[ai] + "\n"; }
        if ask_above.len > 0 { ask_above = ask_above.slice(0, ask_above.len - 1) + ""; }
        bool go_on = satellite_ask("install " + list_text(wanted) + "?", ask_above);
        if !go_on { jout << "nothing was installed" << nl; return pre_fail; }
    }
    bool agreed_before = g_agreed;
    g_agreed = true;
    i64 rc = pre_fail;
    String failed = "";
    bool jexcmp_done = false;                                        // the compiler itself was installed (its helpers do not wait for the others)                                              // the tools that could not be installed: told at the end, the others were done
    bool with_libs = false;
    bool with_jex = false;
    prefetch_tools(wanted, text, dir);                                // several tools: their files come at the same time (library cgate)
    pic_hold_stop();
    if wanted.len >= 2 {
        pic_start();
        if want_update { g_pic_verb = "updating"; for wi in 0..wanted.len { pic_dot(wanted[wi] + "", "y"); } }       // yellow: older; green when it is up to date
        else { g_pic_verb = "installing"; }
    }
    for k in 0..wanted.len {
        String name = wanted[k];
        if wanted.len >= 2 { pic_show(name + "", k, wanted.len); }          // the picture of the install (library anim), between the items
        if name == "jexcmp" { with_jex = true; jout << "cnf: jexcmp is the compiler with its standard library and the command jex (a library you need later: jex install NAME)" << nl; }       // the whole toolchain at once
        if name.starts_with("http://") || name.starts_with("https://") {          // a link: cnf takes a tool or a package by NAME, a program by its .cpk file
            err("cnf: a link is not a name: " + name + "\n  to get a tool or a package:  cnf install NAME   (cnf search WORD finds the name)\n  to install a program that you downloaded:  cnf install FILE.cpk\n");
            rc = 1;
            continue;
        }
        bool known = false;
        String[] ls = text.split("\n");
        for i in 0..ls.len { if ls[i].starts_with(name + "|") { known = true; } }
        if !known {                                                  // not a tool: maybe a package of cnf-pkg (git, clang ...)
            String[] pw = arr(4);
            pw.push("jc");
            pw.push("pkg");
            pw.push("install");
            pw.push(name + "");
            g_pkg_quiet_missing = true;                                  // the package lookup does not say "nothing called" itself: the one message below does
            i64 pkrc = cmd_pkg(pw);
            g_pkg_quiet_missing = false;
            String rname = name + "";
            if pkrc != 0 && recipe_exists(rname) {                       // no ready package, but a recipe: build it here (it asks first: it takes minutes)
                if person_agrees("cnf: there is no ready package of " + name + ", but it can be built from its source here (a few minutes). Build it?") {
                    pkrc = cmd_build(name + "");
                    if pkrc == 0 { continue; }
                    rc = 1;
                    failed = failed + " " + name;
                    continue;
                }
            }
            if pkrc != 0 {
                String[] tn = arr(16);
                for i in 0..ls.len { String[] tw = ls[i].split("|"); if tw.len > 0 { tn.push(tw[0] + ""); } }
                String near = near_names(name + "", tn);
                String hint = "";
                if near.len > 0 {
                    hint = "; did you mean: " + near;
                    i64 comma = near.find(",");
                    String first = near + "";
                    if comma >= 0 { first = near.slice(0, comma); }
                    offer_command("cnf install " + first);
                }
                err("cnf: there is no tool or package '" + name + "'" + hint + " (cnf tools, cnf search WORD)\n");
                rc = 1;
            }
            continue;
        }
        if !g_versions_loaded { g_versions_text = tool_versions_text(dir); g_versions_loaded = true; }
        String ver = tool_latest(g_versions_text, name);                      // the same list that  cnf update  showed (one file, so the two cannot disagree)
        String src = tool_source(dir, name);
        String repo_note = "";
        if src.len > 0 { String rv = repo_latest(dir, name, src); if rv.len > 0 { ver = rv; String[] srcw = src.split(" "); repo_note = srcw[0] + ""; }
            else if g_repo_force.len > 0 { String[] srcv = src.split(" "); err("cnf: no release of " + name + " was found in the repository " + g_repo_force + " (tag " + srcv[1] + "); nothing was installed\n"); rc = 1; failed = failed + " " + name; continue; } }
        if ver.len == 0 {
            String lv = dir + "/." + name + ".latest";
            if !download(bust(tools_raw() + "/tools/" + name + "/LATEST"), lv, true) { rc = 1; failed = failed + " " + name; continue; }
            switch Fs::read_text(lv) {
                Result::Ok(t): { ver = t.trim() + ""; }
                Result::Err(e): { }
            }
            Fs::remove(lv);
        }
        if ver.len == 0 { err("cnf: cannot read the newest version of " + name + "\n"); rc = 1; failed = failed + " " + name; continue; }
        String base = tools_dl() + "/" + name + "-v" + ver;
        if repo_note.len > 0 { base = repo_base(src, ver); }                         // the release of the owner of the tool
        String tmp = dir + "/." + name + ".new";
        String sums = dir + "/." + name + ".sums";
        if !download(base + "/SHA256SUMS", sums, true) { rc = 1; failed = failed + " " + name; continue; }
        if !download(base + "/" + name, tmp, g_quiet == 1) { Fs::remove(sums); rc = 1; failed = failed + " " + name; continue; }
        String want = "";
        switch Fs::read_text(sums) {
            Result::Ok(t): {
                String[] sl = t.split("\n");
                for i in 0..sl.len {
                    String[] w = sl[i].trim().split(" ");
                    if w.len >= 2 && w[w.len - 1] == name { want = w[0]; }
                    String tarname = name + "-files.tar";
                    if w.len >= 2 && w[w.len - 1] == tarname { Fs::write_text(sums + ".keep", w[0]); }
                }
            }
            Result::Err(e): { }
        }
        Fs::remove(sums);
        String have = "";
        switch Sha256::file(tmp) {
            Result::Ok(h): { have = h; }
            Result::Err(e): { }
        }
        if want.len == 0 || want != have {
            Fs::remove(tmp);
            Fs::remove(sums + ".keep");
            err("cnf: the checksum of " + name + " does not match, nothing was installed\n");
            rc = 1;
            continue;
        }
        Sys::chmod(tmp.c(), MODE_DIR);
        if !put_in_place(tmp, dir + "/" + name) { rc = 1; failed = failed + " " + name; continue; }
        // the files of the tool (the library of the compiler): NAME-files.tar, when it is in the release; it goes into the folder of the tool
        String extra = "";
        switch Fs::read_text(sums + ".keep") {
            Result::Ok(t): { extra = t; }
            Result::Err(e): { }
        }
        if extra.len > 0 {
            String tarfile = dir + "/." + name + ".files.tar";
            if download(base + "/" + name + "-files.tar", tarfile, g_quiet == 1) {
                String thave = "";
                switch Sha256::file(tarfile) {
                    Result::Ok(h): { thave = h; }
                    Result::Err(e): { }
                }
                if thave == extra { if !untar(tarfile, dir) { rc = 1; } } else { err("cnf: the checksum of the files of " + name + " does not match\n"); rc = 1; }
                Fs::remove(tarfile);
            } else { rc = 1; }
            Fs::remove(sums + ".keep");
        }
        String before = "";                                             // the marker is written below, so it still holds the old version here (none: a new install)
        if Fs::exists(dir + "/." + name + ".version") { switch Fs::read_text(dir + "/." + name + ".version") { Result::Ok(t): { before = t.trim() + ""; } Result::Err(e): { } } }
        String how = "install";
        if before.len > 0 { how = "upgrade"; }
        String hist_old = before;
        if repo_note.len > 0 { hist_old = before + " from " + repo_note; }
        history_add(dir, how, name, ver, hist_old);
        Fs::write_text(dir + "/." + name + ".version", ver);
        if wanted.len >= 2 && pic_live() && g_pic_lines > 0 { g_scan_log = g_scan_log + "installed " + shown_name(name) + " " + ver + "\n"; }
        else { jout << "installed " << shown_name(name) << " " << ver << nl; }
        pic_dot(name + "", "g");
        if name == "jexcmp" {
            jexcmp_done = true;
            drop_old_compiler(dir);
            String[] lb = arr(4);                                                                           // the short name jexc (two names: jexcmp and jexc)
            lb.push("-sf");
            lb.push(dir + "/jexcmp");
            lb.push(dir + "/jexc");
            Proc::run("ln", lb);
        }
        if name == "jbox" || name == "zipj" || name == "tarj" {                                             // its commands as links next to it
            String[] ja = arr(2);
            ja.push("--install");
            ja.push(dir);
            Proc::run(dir + "/" + name, ja);
        }
    }
    if lookfail.len > 0 { jout << "fail: could not read the newest version of:\n" << lookfail; }
    if failed.len > 0 { err("cnf: not installed:" + failed + "  (the others were done; run the same command again to try these again)\n"); }
    if with_jex && jexcmp_done {                                    // jex (the command that fetches the libraries) comes with the compiler
        String[] jw = arr(4);
        jw.push("jc");
        jw.push("install");
        jw.push("jex");
        if cmd_tool(jw, 1) != 0 { rc = 1; }
    }
    if with_libs { if install_all_libs() != 0 { rc = 1; } }
    String where = env_or("PREFIX", "");
    if wanted.len >= 2 && g_pic_lines > 0 { pic_show("", wanted.len, wanted.len); }                  // the last frame shows the whole log
    pic_finish();
    if rc == 0 && wanted.len > 0 && where.contains("com.cmf") { jout << "cnf restart  uses the new versions" << nl; offer_command("cnf restart"); }
    prefetch_clear(dir);
    g_agreed = agreed_before;
    return rc;
}

i64 cmd_library(String[] av, i64 at) {
    if av.len <= at { return usage(); }
    String cmd = av[at];
    if cmd == "list" { return cmd_list(); }
    if cmd == "installed" { return cmd_installed(); }
    if cmd == "install" || cmd == "remove" || cmd == "unstall" || cmd == "uninstall" {
        if av.len <= at + 1 { return usage(); }
        i64 lrc = 0;
        for k in (at + 1)..av.len {                                  // every name given: cnf lib install png sprite tilemap
            String name = av[k];
            i64 one = 0;
            if cmd == "install" { one = cmd_install(name); } else { one = cmd_remove(name); }
            if one != 0 { lrc = one; }
        }
        return lrc;
    }
    return usage();
}

// cnf pack list | cnf pack install NAME: a pack is a list of tools and packages (pack/NAME.txt of cnf-pkg); every line is installed
i64 cmd_pack(String[] a) {
    String me = self_path();
    if me.len == 0 { err("cnf: cannot find where this program is\n"); return 1; }
    String tmp = me + ".pack";
    if a.len < 3 || a[2] == "list" {
        if !download(tools_raw() + "/pack/index.txt", tmp, true) { err("cnf: cannot fetch the list of packs\n"); return 1; }
        switch Fs::read_text(tmp) {
            Result::Ok(t): { String[] ls = t.split("\n"); for i in 0..ls.len { String[] f = ls[i].split("|"); if f.len >= 2 { jout << f[0] << "  " << f[1] << "\n"; } } }
            Result::Err(e): { }
        }
        Fs::remove(tmp);
        jout << "(cnf pack install NAME)\n";
        return 0;
    }
    if a[2] != "install" || a.len < 4 { err("usage: cnf pack list | cnf pack install NAME\n"); return 1; }
    String name = a[3] + "";
    if !download(tools_raw() + "/pack/" + name + ".txt", tmp, true) { err("cnf: there is no pack named " + name + " (cnf pack list)\n"); return 1; }
    String[] w = arr(16);
    w.push("jc");
    w.push("install");
    switch Fs::read_text(tmp) {
        Result::Ok(t): {
            String[] ls = t.split("\n");
            for i in 0..ls.len { String n = ls[i].trim(); if n.len > 0 && n[0] != '#' { w.push(n + ""); } }
        }
        Result::Err(e): { }
    }
    Fs::remove(tmp);
    if w.len < 3 { err("cnf: the pack " + name + " is empty\n"); return 1; }
    return cmd_tool(w, 1);
}
