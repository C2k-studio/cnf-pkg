// libcmds.j: jex search, info, new and publish (owner, 2026-12-20: the words  jex search NAME / install / remove / update / list / info / new / publish )

// the table of the libraries of the repository (docs/README.md of Jcmp-libs): | [`<name>`](name.md) | 0.1.0 | what it is |   -> "name\tversion\twhat\n" for each row; "" when it cannot be read
String libs_table(String dir) {
    String[] where = index_addresses();
    String tmp = dir + "/.table.tmp";
    for i in 0..where.len {
        String w = where[i] + "";
        if !w.ends_with("index.txt") { continue; }
        String addr = w.slice(0, w.len - 9) + "docs/README.md";
        if download_one(addr, tmp, true) {
            String out = "";
            switch Fs::read_text(tmp) {
                Result::Ok(t): {
                    String[] ls = t.split("\n");
                    for k in 0..ls.len {
                        String l = ls[k].trim() + "";
                        if !l.starts_with("| [`<") { continue; }
                        String[] c = l.split("|");
                        if c.len < 4 { continue; }
                        String nm = c[1].trim() + "";
                        i64 a = nm.find("<");
                        i64 b = nm.find(">");
                        if a < 0 || b < a { continue; }
                        out = out + nm.slice(a + 1, b) + "\t" + c[2].trim() + "\t" + c[3].trim() + "\n";
                    }
                }
                Result::Err(e): { }
            }
            Fs::remove(tmp);
            return out;
        }
    }
    return "";
}

String table_what(String table, String name) {
    String[] ls = table.split("\n");
    for i in 0..ls.len {
        String[] c = ls[i].split("\t");
        if c.len >= 3 && c[0] == name { return c[2] + ""; }
    }
    return "";
}

// the version in the header of an installed library: the first line is  // NAME VERSION -- ...
String header_version(String path, String name) {
    switch Fs::read_text(path) {
        Result::Ok(t): {
            String[] ls = t.split("\n");
            if ls.len > 0 {
                String prefix = "// " + name + " ";
                String first = ls[0] + "";
                if first.starts_with(prefix) {
                    String[] w = first.slice(prefix.len, first.len).split(" ");
                    return w[0] + "";
                }
            }
        }
        Result::Err(e): { }
    }
    return "";
}

// jex search WORD: the libraries whose name or description has the word (no word: all)
i64 cmd_search(String[] a) {
    String word = "";
    if a.len > 2 { word = a[2].lower() + ""; }
    String dir = lib_dir();
    if !make_dir(dir) { return 1; }
    String index = fetch_index(dir);
    if index.len == 0 { return 1; }
    String table = libs_table(dir);
    String[] lines = index.split("\n");
    i64 found = 0;
    for i in 0..lines.len {
        String line = lines[i].trim();
        if line.len == 0 || line.starts_with("#") { continue; }
        String[] w = line.split(" ");
        if w.len < 4 { continue; }
        String nm = w[0] + "";
        String what = table_what(table, nm);
        String hay = nm.lower() + " " + what.lower();
        if word.len > 0 && !hay.contains(word) { continue; }
        String mark = " ";
        if Fs::exists(dir + "/" + nm + ".j") { mark = "*"; }
        String pad = nm + "";
        while pad.len < 14 { pad = pad + " "; }
        jout << mark << " " << pad << " " << w[1] << "  " << what << nl;
        found += 1;
    }
    if found == 0 { jerr << "jex: no library with \"" << word << "\" (jex list shows all)\n"; return 1; }
    return 0;
}

// jex info NAME: one library in full
i64 cmd_info(String[] a) {
    if a.len < 3 { jerr << "jex: info needs a name   (jex help info)\n"; return 2; }
    String name = a[2] + "";
    String dir = lib_dir();
    if !make_dir(dir) { return 1; }
    String index = fetch_index(dir);
    if index.len == 0 { return 1; }
    String[] e = find_entry(index, name);
    if e.len < 4 { jerr << "jex: no library named " << name << " (jex search WORD)\n"; return 1; }
    String table = libs_table(dir);
    String what = table_what(table, name);
    String have = "";
    if Fs::exists(dir + "/" + name + ".j") { have = header_version(dir + "/" + name + ".j", name); if have.len == 0 { have = "(version unknown)"; } }
    jout << name << "  " << e[1] << nl;
    if what.len > 0 { jout << "  what       " << what << nl; }
    if have.len > 0 { jout << "  installed  " << have << nl; } else { jout << "  installed  no   (jex install " << name << ")" << nl; }
    jout << "  use        #import <" << name << ">" << nl;
    jout << "  from       " << e[2] << nl;
    jout << "  sha256     " << e[3] << nl;
    String[] where = index_addresses();
    for i in 0..where.len {
        String w = where[i] + "";
        if w.ends_with("index.txt") { jout << "  docs       " << w.slice(0, w.len - 9) << "docs/" << name << ".md" << nl; break; }
    }
    return 0;
}

bool good_name(String n) {
    if n.len == 0 || n.len > 32 { return false; }
    for i in 0..n.len {
        char c = n[i];
        bool ok = (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '_';
        if !ok { return false; }
        if i == 0 && c >= '0' && c <= '9' { return false; }
    }
    return true;
}

// jex new NAME: a folder with a library to fill in: NAME.j (header, license), test_NAME.jex, README.md
i64 cmd_new(String[] a) {
    if a.len < 3 { jerr << "jex: new needs a name   (jex help new)\n"; return 2; }
    String name = a[2] + "";
    if !good_name(name) { jerr << "jex: the name is small letters, digits and _ (it starts with a letter, 32 at most): " << name << "\n"; return 2; }
    if Fs::exists(name) { jerr << "jex: " << name << " is there already: nothing was written\n"; return 1; }
    if !make_dir(name) { return 1; }
    String lib = "// " + name + " 0.1.0 -- one line about what it does.   #import <" + name + ">   (license: MPL-2.0)\\n";
    lib = lib.replace("\\n", "\n");
    lib = lib + "//   needs: a jexcmp that has the words you use (say which)\n//   Example:\n//       " + name + "_hello();\n\nvoid " + name + "_hello() {\n    jout << \"" + name + " works\\n\";\n}\n";
    String test = "#import <" + name + ">\n\ni64 main() {\n    " + name + "_hello();\n    return 0;\n}\n";
    String readme = "# " + name + "\n\nWhat it is, in one sentence.\n\n## Use\n```\n#import <" + name + ">\n" + name + "_hello();\n```\n\n## Limits\nWhat it cannot do (and the systems it was tried on).\n\nLicense: MPL-2.0.\n";
    Fs::write_text(name + "/" + name + ".j", lib);
    Fs::write_text(name + "/test_" + name + ".jex", test);
    Fs::write_text(name + "/README.md", readme);
    jout << "made " << name << "/: " << name << ".j  test_" << name << ".jex  README.md" << nl;
    jout << "next: write the library, then  cd " << name << "  and  jex publish   (it checks it)" << nl;
    return 0;
}

// jex publish [DIR]: checks a library folder the way the index wants it, and says what to send. Nothing is uploaded: a library enters Jcmp-libs through a pull request (the owner reads it)
i64 cmd_publish(String[] a) {
    String dir = ".";
    if a.len > 2 { dir = a[2] + ""; }
    String abs = dir + "";
    String name = "";
    Result<String[], Error> r = Dir::list(dir);
    if r.is_err() { jerr << "jex: cannot read " << dir << "\n"; return 1; }
    String[] names = r.take();
    for i in 0..names.len {
        String f = names[i] + "";
        if f.ends_with(".j") && !f.starts_with("test_") { name = f.slice(0, f.len - 2) + ""; break; }
    }
    if name.len == 0 { jerr << "jex: no NAME.j in " << dir << " (jex new NAME makes one)\n"; return 1; }
    i64 bad = 0;
    String path = dir + "/" + name + ".j";
    String have = header_version(path, name);
    if !good_name(name) { jerr << "FAIL  the name \"" << name << "\" is small letters, digits and _\n"; bad += 1; }
    if have.len == 0 { jerr << "FAIL  the first line must be  // " << name << " VERSION -- what it does.   #import <" << name << ">\n"; bad += 1; }
    else { jout << "ok    version " << have << nl; }
    String text = "";
    switch Fs::read_text(path) { Result::Ok(t): { text = t; } Result::Err(e): { } }
    String firstline = "";
    String[] tl = text.split("\n");
    if tl.len > 0 { firstline = tl[0] + ""; }
    if !firstline.contains("#import <" + name + ">") { jerr << "FAIL  the first line must say  #import <" << name << ">\n"; bad += 1; } else { jout << "ok    the import line" << nl; }
    if !firstline.contains("license") { jerr << "FAIL  the first line must name the license  (license: MPL-2.0)\n"; bad += 1; } else { jout << "ok    the license" << nl; }
    if !Fs::exists(dir + "/README.md") { jerr << "FAIL  README.md (what it is, how to use it, its limits)\n"; bad += 1; } else { jout << "ok    README.md" << nl; }
    String testfile = dir + "/test_" + name + ".jex";
    if !Fs::exists(testfile) { jerr << "FAIL  test_" << name << ".jex (a program that uses it and prints something checkable)\n"; bad += 1; }
    else {
        jout << "ok    test_" << name << ".jex" << nl;
        String[] ca = arr(4);
        ca.push(testfile); ca.push("-o"); ca.push(dir + "/.publish_test");
        Result<String, Error> cr = Proc::output("jexcmp", ca);
        if cr.is_err() { jerr << "FAIL  the test does not build with jexcmp (jexcmp " << testfile << ")\n"; bad += 1; }
        else { jout << "ok    the test builds" << nl; Fs::remove(dir + "/.publish_test"); }
    }
    if bad > 0 { jerr << "jex: " << bad << " thing(s) to fix: nothing to publish yet\n"; return 1; }
    jout << nl << "The library is ready. To publish it:" << nl;
    jout << "  1. fork https://github.com/C2k-studio/Jexcmp-libs and put  " << name << ".j  in libs/ and a page  " << name << ".md  in docs/" << nl;
    jout << "  2. run  sh tools/add.sh " << name << " " << have << "  and  sh tools/check.sh  in the fork (they write the line of index.txt)" << nl;
    jout << "  3. open a pull request: the library is in the index when it is merged" << nl;
    return 0;
}

// ---------------------------------------------------------------- jex test [DIR] [--phone]: the tests of a library on the phone and on simucli
String test_q(String s) { return "'" + s.replace("'", "'\\''") + "'"; }
i64 test_sh(String cmd) {
    String[] a = arr(4);
    a.push("-c"); a.push(cmd + "");
    Result<i64, Error> r = Proc::run("sh", a);
    if r.is_err() { return 127; }
    return r.take();
}
String test_read(String path) {
    switch Fs::read_text(path + "") { Result::Ok(t): { return t; } Result::Err(e): { } }
    return "";
}
String test_tmp() {
    switch Env::get("TMPDIR") { Option::Some(t): { if t.len > 0 { return t + ""; } } Option::None: { } }
    return "/tmp";
}

// one test file: built and run on the phone, then (when simucli is there) the same ARM64 program, an x86-64 build and a Windows build on simucli;
// every output and exit code must be the one of the phone (and the file NAME.out when it is there). Returns the number of differences.
i64 test_one(String dir, String file, bool sim) {
    String w = test_tmp() + "/jextest_" + stg(Sys::getpid());
    test_sh("mkdir -p " + test_q(w + ""));
    String src = dir + "/" + file;
    String inc = "-I " + test_q(dir + "");
    i64 bad = 0;
    jout << file << nl;
    i64 brc = test_sh("jexcmp " + inc + " " + test_q(src) + " -o " + test_q(w + "/p") + " 2> " + test_q(w + "/p.err"));
    if brc != 0 { jout << "  FAIL  the build for the phone\n"; jout << test_read(w + "/p.err").slice(0, 300) << nl; test_sh("rm -rf " + test_q(w)); return 1; }
    i64 prc = test_sh(test_q(w + "/p") + " > " + test_q(w + "/p.out") + " 2>/dev/null </dev/null");
    String pout = test_read(w + "/p.out");
    String want = dir + "/" + file.slice(0, file.len - 4) + ".out";
    bool has_want = Fs::exists(want + "");
    if has_want {
        if test_read(want + "") == pout { jout << "  ok    phone (output is the " << file.slice(0, file.len - 4) << ".out)\n"; }
        else { jout << "  FAIL  phone: the output differs from " << want << nl; bad += 1; }
    } else if prc == 0 { jout << "  ok    phone (exit 0; no .out file to compare)\n"; }
    else { jout << "  FAIL  phone: exit " << prc << nl; bad += 1; }
    if sim {
        String[] tg = arr(3);
        tg.push("arm64"); tg.push("x64"); tg.push("win64");
        for i in 0..tg.len {
            String t = tg[i] + "";
            String exe = w + "/p";
            if t != "arm64" {
                exe = w + "/" + t;
                i64 xrc = test_sh("jexcmp -target " + t + " " + inc + " " + test_q(src) + " -o " + test_q(exe) + " 2> " + test_q(w + "/e.err"));
                if xrc != 0 { jout << "  FAIL  simucli " << t << ": the build fails\n"; bad += 1; continue; }
            }
            i64 src_rc = test_sh("timeout 600 simucli run " + test_q(exe) + " > " + test_q(w + "/s.out") + " 2>/dev/null </dev/null");
            String sout = test_read(w + "/s.out");
            if sout == pout && src_rc == prc { jout << "  ok    simucli " << t << " (same output, exit " << src_rc << ")\n"; }
            else { jout << "  FAIL  simucli " << t << ": output or exit differs (phone exit " << prc << ", simucli exit " << src_rc << ")\n"; bad += 1; }
        }
    }
    test_sh("rm -rf " + test_q(w));
    return bad;
}

i64 cmd_test(String[] a) {
    String dir = ".";
    bool phone_only = false;
    for i in 2..a.len {
        String x = a[i] + "";
        if x == "--phone" { phone_only = true; } else { dir = x + ""; }
    }
    Result<String[], Error> r = Dir::list(dir);
    if r.is_err() { jerr << "jex: cannot read " << dir << "\n"; return 1; }
    String[] names = r.take();
    i64 src0 = test_sh("command -v simucli >/dev/null 2>&1");
    bool sim = !phone_only && src0 == 0;
    if !phone_only && !sim { jout << "(simucli is not here: only the phone is tried;  cnf install simucli  adds the others)\n"; }
    i64 bad = 0; i64 n = 0;
    for i in 0..names.len {
        String f = names[i] + "";
        if f.starts_with("test_") && f.ends_with(".jex") { n += 1; bad += test_one(dir + "", f, sim); }
    }
    if n == 0 { jerr << "jex: no test_*.jex in " << dir << "   (jex new NAME makes one)\n"; return 1; }
    if bad > 0 { jerr << "jex test: " << bad << " difference(s) in " << n << " test(s)\n"; return 1; }
    jout << "jex test: " << n << " test(s) ok" << nl;
    return 0;
}
