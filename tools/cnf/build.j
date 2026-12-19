// build.j: a package that has no ready archive is BUILT on this phone from its recipe (pkg/recipes/NAME.sh in the repository of the tools).
// `cnf build NAME` does it; `cnf install NAME` offers it when the name is not a tool and not a ready package but a recipe exists.
// The steps: fetch the recipe (and lib.sh, repack_tree.py), install what the recipe needs (a line "# needs: a b c": ready packages), run the recipe (it fetches the source of the
// authors, checks nothing is wrong, builds with the compiler here, packs an archive), then unpack that archive like any package (it is recorded: cnf unstall NAME removes it).
// The recipe is told the prefix of THIS phone (PREFIX), because a server keeps the paths of the machine it was built on.

String build_base() { return tools_raw() + "/pkg"; }

// the text of the "# needs:" line of a recipe, "" when it has none
String recipe_needs(String text) {
    String[] ls = text.split("\n");
    for i in 0..ls.len {
        String l = ls[i] + "";
        if l.starts_with("# needs:") { return l.slice(8, l.len).trim(); }
    }
    return "";
}

// is there a recipe for NAME (a few bytes are fetched)?
bool recipe_exists(String name) {
    if !name_ok(name) { return false; }
    String tmp = pkg_root() + "/.recipe-" + name + ".probe";
    bool ok = download(bust(build_base() + "/recipes/" + name + ".sh"), tmp, true);
    Fs::remove(tmp);
    return ok;
}

// 0: built and installed; 1: failed; the messages say why
i64 cmd_build(String name) {
    if !name_ok(name) { err("cnf: '" + name + "' is not a name (letters, digits, - and _)\n"); return 1; }
    if pkg_installed(name) { jout << "cnf: " << name << " is installed already (cnf unstall " << name << " to build it again)\n"; return 0; }
    String root = pkg_root();
    String work = root + "/.build-" + name;
    Dir::remove(work);
    make_dir(work);
    make_dir(work + "/pkg");
    make_dir(work + "/pkg/recipes");
    String rec = work + "/pkg/recipes/" + name + ".sh";
    if !download(bust(build_base() + "/recipes/" + name + ".sh"), rec, true) { err("cnf: there is no recipe for " + name + " (cnf search WORD)\n"); Dir::remove(work); return 1; }
    if !download(bust(build_base() + "/recipes/lib.sh"), work + "/pkg/recipes/lib.sh", true) { err("cnf: cannot fetch lib.sh of the recipes\n"); Dir::remove(work); return 1; }
    if !download(bust(build_base() + "/repack_tree.py"), work + "/pkg/repack_tree.py", true) { err("cnf: cannot fetch repack_tree.py\n"); Dir::remove(work); return 1; }
    String text = "";
    switch Fs::read_text(rec) { Result::Ok(t): { text = t; } Result::Err(e): { } }
    // what the build needs: ready packages (the compiler, make, the libraries), then it can start
    String needs = recipe_needs(text);
    if needs.len > 0 {
        String index = pkg_fetch_index();
        String[] nw = needs.split(" ");
        String[] missing = arr(8);
        for i in 0..nw.len { String n = nw[i] + ""; if n.len > 0 && !pkg_installed(n) { missing.push(n); } }
        if missing.len > 0 {
            jout << "cnf: the build needs " << list_text(missing) << "\n";
            for i in 0..missing.len {
                if pkg_install(index, missing[i] + "", 0) != 0 { err("cnf: cannot install " + missing[i] + ", needed to build " + name + "\n"); Dir::remove(work); return 1; }
            }
        }
    }
    String dist = work + "/dist";
    make_dir(dist);
    jout << "cnf: building " << name << " from its source (a few minutes; Ctrl-C stops it)\n";
    String[] sa = arr(4);
    sa.push("-c");
    sa.push("PREFIX='" + root + "/usr' sh '" + rec + "' '" + dist + "'");
    Result<i64, Error> rr = Proc::run("sh", sa);
    if rr.is_err() || rr.take() != 0 { err("cnf: the build of " + name + " failed (the lines above say where)\n"); Dir::remove(work); return 1; }
    // the archive that the recipe made: NAME-VERSION-ARCH.tar.gz
    String[] la = arr(4);
    la.push("-c");
    la.push("ls '" + dist + "' | grep '^" + name + "-.*\\.tar\\.gz$' | head -1");
    Result<String, Error> lo = Proc::output("sh", la);
    String arch = "";
    if lo.is_ok() { arch = lo.take().trim() + ""; }
    if arch.len == 0 { err("cnf: the recipe made no archive for " + name + "\n"); Dir::remove(work); return 1; }
    String ver = arch.slice(name.len + 1, arch.len);
    i64 dash = ver.find("-");
    if dash > 0 { ver = ver.slice(0, dash); }
    make_dir(pkg_state());
    tar_names = "";
    tar_record = true;
    bool ok = untar(dist + "/" + arch, root);
    tar_record = false;
    if !ok { err("cnf: cannot unpack " + name + "\n"); Dir::remove(work); return 1; }
    relocate_scripts(root, tar_names);
    Result<i64, Error> wr = Fs::write_bytes(pkg_state() + "/" + name + ".list", ver + "\n" + tar_names);
    Dir::remove(work);
    if !wr.is_ok() { err("cnf: cannot write the list of " + name + "\n"); return 1; }
    jout << "cnf: " << name << " " << ver << " is built and installed\n";
    return 0;
}
