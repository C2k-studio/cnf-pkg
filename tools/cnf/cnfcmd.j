// cnfcmd.j: clean all, autoremove, verify, repo (the road to cnf; ideas from dnf: clean all, autoremove, verify, repo)

String ex_dir() {
    String me = self_path();
    String dir = default_bin_dir();
    i64 slash = 0 - 1;
    for i in 0..me.len { if me[i] == '/' { slash = i; } }
    if slash > 0 { dir = me.slice(0, slash); }
    return dir;
}

String[] dir_names(String dir) {
    String[] none = arr(1);
    switch Dir::list(dir) { Result::Ok(n): { return n; } Result::Err(e): { return none; } }
    return none;
}

// cnf clean all: the leftovers (downloads that stopped, the cached lists, the sums); asks first, -y does not
i64 cmd_clean(String[] a, String dir) {
    String[] names = dir_names(dir);
    String[] gone = arr(8);
    for i in 0..names.len {
        String n = names[i] + "";
        bool junk = n == ".tools.look" || n == "ex.tools" || (n.starts_with(".") && (n.ends_with(".new") || n.ends_with(".sums") || n.ends_with(".sums.keep") || n.ends_with(".latest")));
        if junk { gone.push(n); }
    }
    if gone.len == 0 { jout << "nothing to clean" << nl; return 0; }
    jout << "leftovers in " << dir << ":" << nl;
    for i in 0..gone.len { jout << "  " << gone[i] << nl; }
    if !person_agrees("remove them?") { jout << "nothing was removed" << nl; return 0; }
    for i in 0..gone.len { Fs::remove(dir + "/" + gone[i]); }
    jout << "removed " << stg(gone.len) << " leftovers" << nl;
    return 0;
}

// cnf autoremove: a marker .NAME.version of a tool that is not there any more (the tool was deleted by hand); asks first
i64 cmd_autoremove(String dir) {
    String[] names = dir_names(dir);
    String[] gone = arr(4);
    for i in 0..names.len {
        String n = names[i] + "";
        if n.starts_with(".") && n.ends_with(".version") && n.len > 9 {
            String tool = n.slice(1, n.len - 8);
            if !Fs::exists(dir + "/" + tool) { gone.push(n); }
        }
    }
    if gone.len == 0 { jout << "nothing to remove" << nl; return 0; }
    jout << "markers of tools that are gone:" << nl;
    for i in 0..gone.len { jout << "  " << gone[i] << nl; }
    if !person_agrees("remove them?") { jout << "nothing was removed" << nl; return 0; }
    for i in 0..gone.len { Fs::remove(dir + "/" + gone[i]); }
    jout << "removed " << stg(gone.len) << " markers" << nl;
    return 0;
}

// cnf verify [NAME]: the SHA-256 of every installed tool against the SHA256SUMS of its release
i64 cmd_verify(String[] a, String dir) {
    String[] names = dir_names(dir);
    i64 bad = 0;
    i64 seen = 0;
    for i in 0..names.len {
        String n = names[i] + "";
        if !(n.starts_with(".") && n.ends_with(".version") && n.len > 9) { continue; }
        String tool = n.slice(1, n.len - 8);
        if a.len > 2 && a[2] != tool { continue; }
        if !Fs::exists(dir + "/" + tool) { continue; }
        String ver = "";
        switch Fs::read_text(dir + "/" + n) { Result::Ok(t): { ver = t.trim() + ""; } Result::Err(e): { } }
        String sums = dir + "/." + tool + ".sums";
        String sumsurl = tools_dl() + "/" + tool + "-v" + ver + "/SHA256SUMS";
        if ver.len == 0 || !download(sumsurl, sums, true) { jout << tool << " " << ver << ": no sums to check against" << nl; continue; }
        String want = "";
        switch Fs::read_text(sums) {
            Result::Ok(t): { String[] sl = t.split("\n"); for k in 0..sl.len { String[] w = sl[k].trim().split(" "); if w.len >= 2 && w[w.len - 1] == tool { want = w[0]; } } }
            Result::Err(e): { }
        }
        Fs::remove(sums);
        String have = "";
        switch Sha256::file(dir + "/" + tool) { Result::Ok(h): { have = h; } Result::Err(e): { } }
        seen += 1;
        if want.len == 0 { jout << tool << " " << ver << ": not in the sums" << nl; }
        else if want == have { jout << tool << " " << ver << ": ok" << nl; }
        else { jout << tool << " " << ver << ": DIFFERENT (changed or from another build)" << nl; bad += 1; }
    }
    if seen == 0 && a.len > 2 { err("cnf: " + a[2] + " is not installed\n"); return 1; }
    if bad > 0 { return 1; }
    return 0;
}

// cnf repo: where ex gets its files from (the two sources and the variables that change them)
i64 cmd_repo() {
    jout << "list and files:  " << tools_raw() << nl;
    jout << "releases:        " << tools_dl() << nl;
    jout << "app index:       " << app_index_address() << nl;
    jout << "package index:   " << env_or("JC_PKG_INDEX", "https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/pkg/index.json") << nl;
    jout << "(JCMPTOOLS_RAW, JCMPTOOLS_DL, EX_APP_INDEX, JC_PKG_INDEX name other places: a mirror, the tests)" << nl;
    return 0;
}

// cnf diroot: everything in the root / : what it is, how many things are inside, and the drive that points into it
// (h: = the home, 0: = the phone storage, r: = the root itself; the same as the prompt of cmsh)
i64 cmd_diroot() {
    String home = env_or("HOME", "");
    String[] names = dir_names("/");
    jout << "r:/  =  /" << nl;
    if names.len == 0 {                                          // Android does not let a program list /: ask for the usual names one by one
        jout << "(this system does not let / be listed; the usual names are tried one by one)" << nl;
        names = "bin boot cache config data dev etc lib mnt odm oem proc product sbin sdcard storage sys system tmp usr var vendor".split(" ");
        String[] present = arr(8);
        for i in 0..names.len { if Dir::exists("/" + names[i]) { present.push(names[i] + ""); } }
        names = present;
    }
    for i in 0..names.len {
        String n = names[i] + "";
        if n == "." || n == ".." { continue; }
        String path = "/" + n;
        String kind = "file";
        String inside = "";
        if Dir::exists(path) {
            kind = "folder";
            String[] sub = dir_names(path);
            if sub.len == 0 { inside = "  (empty or not readable)"; } else { inside = "  " + stg(sub.len) + " items"; }
        }
        String drive = "";
        if home.starts_with(path + "/") || home == path { drive = "  <- h: (home) is in here"; }
        if n == "sdcard" || n == "storage" { drive = "  <- 0: (phone) is in here"; }
        jout << "  r:/" << n << "  " << kind << inside << drive << nl;
    }
    return 0;
}
