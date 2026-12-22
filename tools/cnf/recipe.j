// recipe.j: a recipe file (recipes/NAME.recipe) is read and built into a package file NAME-VERSION-PLATFORM.cnfpkg (orders/CNF-PKG-SYSTEM.md, sections 2 and 3).
// `cnf build --recipe FILE [--out DIR]`: a clean folder, the source (its sha256 is checked), the build steps, the install lines into a staging folder, the test, then the package.
// A line of a recipe is  key: value.  The keys build, install, test and patches may repeat (one step each). Lines that start with # are notes.

// the value of a single key ("" when it has none); the last one wins
String recipe_get(String[] lines, String key) {
    String v = "";
    String want = key + ":";
    for i in 0..lines.len {
        String l = lines[i] + "";
        if l.starts_with(want) { v = l.slice(want.len, l.len).trim() + ""; }
    }
    return v;
}

// every value of a key that may repeat
String[] recipe_all(String[] lines, String key) {
    String[] r = arr(8);
    String want = key + ":";
    for i in 0..lines.len {
        String l = lines[i] + "";
        if l.starts_with(want) { r.push(l.slice(want.len, l.len).trim() + ""); }
    }
    return r;
}

// what is wrong with the recipe, one text; "" when it is good
String recipe_problem(String[] lines) {
    String name = recipe_get(lines, "name");
    String ver = recipe_get(lines, "version");
    if name.len == 0 { return "the recipe has no name:"; }
    if !name_ok(name) { return "name: '" + name + "' is not a name (letters, digits, - and _)"; }
    if ver.len == 0 { return "the recipe has no version:"; }
    if ver.contains("/") || ver.contains(" ") { return "version: '" + ver + "' must not have a / or a space"; }
    if recipe_all(lines, "build").len == 0 { return "the recipe has no build: step"; }
    if recipe_all(lines, "install").len == 0 { return "the recipe has no install: line"; }
    return "";
}

// the files below a folder, relative names, in the order of the folder
void recipe_files(String base, String sub, String[] out) {
    String dir = base;
    if sub.len > 0 { dir = base + "/" + sub; }
    switch Dir::list(dir) {
        Result::Ok(names): {
            for i in 0..names.len {
                String n = names[i] + "";
                String rel = n;
                if sub.len > 0 { rel = sub + "/" + n; }
                if Dir::exists(base + "/" + rel) { recipe_files(base, rel, out); } else { out.push(rel); }
            }
        }
        Result::Err(e): { }
    }
}

// a shell step in a folder, its output into the log; true when it succeeded
bool recipe_step(String dir, String step, String log, String env) {
    String[] sa = arr(4);
    sa.push("-c");
    sa.push("cd '" + dir + "' && " + env + " sh -c '" + step.replace("'", "'\\''") + "' >> '" + log + "' 2>&1");
    Result<i64, Error> r = Proc::run("sh", sa);
    if !r.is_ok() { return false; }
    return r.take() == 0;
}

void recipe_tail(String log) {
    String[] ta = arr(4);
    ta.push("-c");
    ta.push("tail -n 20 '" + log + "' >&2");
    Proc::run("sh", ta);
}

// 0: the package file is made; 1: a step failed; 2: the recipe or the words are wrong
i64 cmd_build_recipe(String file, String outdir) {
    String text = "";
    switch Fs::read_text(file) { Result::Ok(t): { text = t; } Result::Err(e): { jerr << "cnf: build: cannot read " << file << "\n"; return 2; } }
    String[] lines = text.split("\n");
    String bad = recipe_problem(lines);
    if bad.len > 0 { jerr << "cnf: build: " << file << ": " << bad << "\n"; return 2; }
    String name = recipe_get(lines, "name");
    String ver = recipe_get(lines, "version");
    String platform = recipe_get(lines, "platforms");
    String[] pw = platform.split(" ");
    String plat = "any";
    String pw0 = "";
    if pw.len > 0 { pw0 = pw[0] + ""; }
    if pw0.len > 0 { plat = pw0; }
    String home = env_or("CNF_HOME", env_or("HOME", ".") + "/.cnf");
    String work = home + "/build/" + name + "-" + ver;
    String log = home + "/logs/" + name + "-" + ver + ".log";
    Dir::remove(work);
    make_dir(home); make_dir(home + "/build"); make_dir(home + "/logs"); make_dir(work); make_dir(work + "/src"); make_dir(work + "/stage");
    Fs::remove(log);
    // the source: "URL-or-PATH sha256=HEX" (no source: the steps make everything)
    String source = recipe_get(lines, "source");
    if source.len > 0 {
        String[] sw = source.split(" ");
        String addr = sw[0] + "";
        String want = "";
        for i in 1..sw.len { String w = sw[i] + ""; if w.starts_with("sha256=") { want = w.slice(7, w.len) + ""; } }
        if want.len == 0 { jerr << "cnf: build: source: needs sha256=HEX (a source that is not checked is not used)\n"; return 2; }
        String got = work + "/source.file";
        if !download(addr, got, true) { jerr << "cnf: build: cannot fetch the source " << addr << "\n"; return 1; }
        String have = "";
        switch Sha256::file(got) { Result::Ok(h): { have = h; } Result::Err(e): { } }
        if have != want { jerr << "cnf: build: the source does not match its sha256 (wanted " << want << ", got " << have << "): nothing was built\n"; Fs::remove(got); return 1; }
        if !untar(got, work + "/src") {
            String[] parts = addr.split("/");
            String last = parts[parts.len - 1] + "";
            if !recipe_step(work, "cp source.file src/'" + last + "'", log, "") { jerr << "cnf: build: cannot keep the source\n"; return 1; }
        }
    }
    String env = "PREFIX=/usr STAGE='" + work + "/stage' SRC='" + work + "/src'";
    String[] steps = recipe_all(lines, "build");
    for i in 0..steps.len {
        String st = steps[i] + "";
        if st == "jexcmp-tool" { jerr << "cnf: build: 'jexcmp-tool' is not built by this step yet\n"; return 2; }
        jout << "cnf: build " << name << ": " << st << "\n";
        if !recipe_step(work + "/src", st, log, env) { jerr << "cnf: build: the step failed: " << st << "\n  the log: " << log << "\n"; recipe_tail(log); return 1; }
    }
    // the install lines:  FROM -> TO   (FROM in the source folder, TO in the package)
    String[] ins = recipe_all(lines, "install");
    for i in 0..ins.len {
        String l = ins[i] + "";
        i64 ar = l.find("->");
        if ar < 0 { jerr << "cnf: build: install: needs  FROM -> TO  : " << l << "\n"; return 2; }
        String from = l.slice(0, ar).trim() + "";
        String to = l.slice(ar + 2, l.len).trim() + "";
        String step = "mkdir -p \"$(dirname 'stage/" + to + "')\" && cp -R 'src/" + from + "' 'stage/" + to + "'";
        if !recipe_step(work, step, log, "") { jerr << "cnf: build: cannot install " << from << " -> " << to << "\n"; recipe_tail(log); return 1; }
    }
    String check = recipe_get(lines, "test");
    if check.len > 0 {
        if !recipe_step(work, check, log, "PATH='" + work + "/stage/bin':\"$PATH\"") { jerr << "cnf: build: the test failed: " << check << "\n"; recipe_tail(log); return 1; }
    }
    // META: the files with their sha256 (the recipe hash and the builder go in the metadata, not in the files)
    String[] fl = arr(16);
    recipe_files(work + "/stage", "", fl);
    String meta = "name " + name + "\nversion " + ver + "\nplatform " + plat + "\ndepends " + recipe_get(lines, "depends") + "\nbuilder cnf " + ex_version() + "\n";
    switch Sha256::file(file) { Result::Ok(h): { meta = meta + "recipe-sha256 " + h + "\n"; } Result::Err(e): { } }
    for i in 0..fl.len {
        String rel = fl[i] + "";
        String h = "";
        switch Sha256::file(work + "/stage/" + rel) { Result::Ok(x): { h = x; } Result::Err(e): { } }
        meta = meta + "file " + h + " " + rel + "\n";
    }
    make_dir(work + "/pack");
    Fs::write_bytes(work + "/pack/META", meta);
    String out = outdir;
    if out.len == 0 { out = "."; }
    make_dir(out);
    String pkg = out + "/" + name + "-" + ver + "-" + plat + ".cnfpkg";
    String pk = "cp -R stage pack/files && cd pack && tar -czf '" + pkg + "' META files";
    String[] pa = arr(4);
    pa.push("-c");
    pa.push("cd '" + work + "' && case '" + pkg + "' in /*) ;; *) echo relative;; esac >/dev/null; " + pk.replace("'" + pkg + "'", "'" + abs_path(pkg) + "'"));
    Result<i64, Error> pr = Proc::run("sh", pa);
    bool packed = pr.is_ok();
    if packed { packed = pr.take() == 0; }
    if !packed { jerr << "cnf: build: cannot make " << pkg << "\n"; return 1; }
    jout << "cnf: made " << pkg << " (" << fl.len << " files)\n";
    return 0;
}

String abs_path(String p) {
    if p.starts_with("/") { return p; }
    String cwd = env_or("PWD", ".");
    if p.starts_with("./") { return cwd + "/" + p.slice(2, p.len); }
    return cwd + "/" + p;
}
