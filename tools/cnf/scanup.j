// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// cnf scanup: looks at every tool of the list: installed or not, the same version as the newest or older. On a terminal a radar sweeps while it looks and the
// last lines of the log flow below it (drawn in place); at the end the whole result stays on the screen to scroll. Not on a terminal: only the result.
#import <anim>

// one line of the result: "ok NAME VERSION", "old NAME HAVE -> NEWEST", "new NAME NEWEST"
String scanup_line(String name, String have, String newest) {
    if have == "" { return "new  " + name + " " + newest + "  (not installed)"; }
    if newest == "" || have == newest { return "ok   " + name + " " + have; }
    return "old  " + name + " " + have + " -> " + newest;
}

String scanup_names(String text) {
    String out = "";
    String[] ls = text.split("\n");
    for i in 0..ls.len {
        String[] p = ls[i].split("|");
        String tl = ls[i].trim() + "";
        if p.len >= 2 && tl.len > 0 { out = out + p[0] + " "; }
    }
    return out.trim() + "";
}

i64 cmd_scanup(String[] a) {
    String dir = default_bin_dir();
    String f = dir + "/.scanup.tools";
    if !download(bust(tools_raw() + "/tools.txt"), f, true) { return fail("the list of tools could not be read"); }
    String list = "";
    switch Fs::read_text(f) {
        Result::Ok(t): { list = t; }
        Result::Err(e): { }
    }
    Fs::remove(f);
    String vtext = tool_versions_text(dir);
    String[] names = scanup_names(list).split(" ");
    String nocolor = env_or("NO_COLOR", "");
    bool live = Sys::isatty(1) == 0 && nocolor == "";
    i64 total = names.len;
    String[] results = arr(total + 1);
    String[] log = arr(8);
    String blips = "";
    i64 shown = 0;
    i64 t0 = Time::now_ms();
    i64 w = 23;
    i64 h = 11;
    for k in 0..total {
        String name = names[k] + "";
        String have = tool_installed_version(dir, name);
        if have == "unknown" { have = "?"; }
        String line = scanup_line(name, have, tool_latest(vtext, name));
        results.push(line);
        String bw = "n";
        if line.starts_with("ok") { bw = "g"; } else if line.starts_with("old") { bw = "y"; }
        i64 hv = 7;
        for ci in 0..name.len { hv = (hv * 31 + (name[ci] & 255)) % 100000; }
        i64 ring = 3 + hv % 8;                                              // a blip for each tool: the place follows from its name, so it is the same on every run
        i64 ang = (hv / 8) % 360;
        i64 bdx = (ring * (Anim::sin1000(ang))) / 1000;
        i64 bdy = 0 - (ring * 5 / 10 * (Anim::cos1000(ang))) / 1000;
        if blips.len > 0 { blips = blips + ";"; }
        blips = blips + stg(bdx) + " " + stg(bdy) + " " + bw;
        if live {
            log.push(line);
            if shown > 0 { jout << "\x1b[" << stg(shown) << "A\x1b[J"; }      // up to the top of the picture, clear it
            i64 t = Time::now_ms() - t0;
            String pic = Anim::radar_color(t, 1600, w, h, blips);
            jout << pic << "\n";
            jout << "  " << Anim::spinner("braille", t) << " looking at " << name << "  " << Anim::bar(k + 1, total, 20) << " " << stg(k + 1) << "/" << stg(total) << "\n";
            i64 from = log.len - 6;
            if from < 0 { from = 0; }
            for j in from..log.len { jout << "  " << log[j] << "\n"; }
            shown = h + 1 + (log.len - from);
            Time::sleep_ms(70);
        }
    }
    if live && shown > 0 { jout << "\x1b[" << stg(shown) << "A\x1b[J"; }
    i64 ok = 0;
    i64 old = 0;
    i64 fresh = 0;
    for i in 0..results.len {
        String r = results[i];
        if r.starts_with("ok") { ok += 1; } else if r.starts_with("old") { old += 1; } else { fresh += 1; }
        if !r.starts_with("ok") || a.len > 2 { jout << r << "\n"; }
    }
    jout << stg(total) << " tools: " << stg(ok) << " up to date, " << stg(old) << " older than the newest, " << stg(fresh) << " not installed\n";
    if old > 0 { jout << "cnf update  brings the older ones up to date\n"; }
    return 0;
}

// cnf prepare: the system libraries come now and wait, and they are kept new (like the base of dnf): pack/base.txt of cnf-pkg lists packages (openssl, zlib, libcurl, ncurses ...).
// What is there stays; every installed package that has a newer version is updated (quiet). The app runs it at its first start and then once a day; the person can run it at any
// time. -q: nothing is said when nothing was done. The libraries of the language are not here: they are the job of jex (jex lib install NAME); the app is not tied to a language.
String prepare_list(String name) {
    String f = default_bin_dir() + "/." + name + ".list";
    if !download(bust(tools_raw() + "/pack/" + name + ".txt"), f, true) { return ""; }
    String t = "";
    switch Fs::read_text(f) {
        Result::Ok(x): { t = x; }
        Result::Err(e): { }
    }
    Fs::remove(f);
    return t;
}

i64 cmd_prepare(String[] a) {
    bool quiet = false;
    for i in 2..a.len { if a[i] == "-q" || a[i] == "--quiet" { quiet = true; } }
    String base = prepare_list("base");
    if base.len == 0 {
        if !quiet { err("cnf: the list could not be read (is there a network?)\n"); }
        return 1;
    }
    i64 ready = 0;
    i64 brought = 0;
    i64 failed = 0;
    String index = pkg_fetch_index();
    if index.len == 0 { if !quiet { err("cnf: the index of the packages could not be read\n"); } return 1; }
    String[] bs = base.split("\n");
    String[] urls = arr(32);
    g_pre_seen = ",";
    for i in 0..bs.len {                                                // the archives of what is missing come at the same time (library cgate)
        String n0 = bs[i].trim() + "";
        if n0.len > 0 && n0[0] != '#' { pkg_collect(index, n0, urls); }
    }
    prefetch(urls, default_bin_dir());
    for i in 0..bs.len {
        String n = bs[i].trim() + "";
        if n.len == 0 || n[0] == '#' { continue; }
        if pkg_installed(n) { ready += 1; continue; }
        if pkg_install(index, n, 0) == 0 { brought += 1; ready += 1; } else { failed += 1; }
    }
    prefetch_clear(default_bin_dir());
    String[] none = arr(1);
    pkg_update(index, false, true, none);                              // the newer versions of every package that is there (quiet, like dnf update)
    if failed > 0 { err("cnf: " + stg(failed) + " could not be brought (run  cnf prepare  again)\n"); }
    String more = "";
    if brought > 0 { more = " (" + stg(brought) + " brought now)"; }
    if !quiet || brought > 0 { jout << "system libraries: " << stg(ready) << " ready" << more << "\n"; }
    if failed > 0 { return 1; }
    return 0;
}
