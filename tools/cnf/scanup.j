// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// cnf scanup: looks at every tool of the list: installed or not, the same version as the newest or older. On a terminal a radar sweeps while it looks and the
// last lines of the log flow below it (drawn in place); at the end the whole result stays on the screen to scroll. Not on a terminal: only the result.
#import <anim>

// a number written as text ("49404681") as a number; 0 when it is not one
i64 whole_text(String t) {
    i64 v = 0;
    switch Num::parse_int(t) { Result::Ok(x): { v = x; } Result::Err(e): { } }
    return v;
}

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

// the description of a tool in the list text ("" when it is not there)
String tool_desc(String list, String name) {
    String[] ls = list.split("\n");
    for i in 0..ls.len {
        if ls[i].starts_with(name + "|") { String[] p = ls[i].split("|"); if p.len >= 2 { return p[1] + ""; } }
    }
    return "";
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
    i64 total = names.len;
    String[] results = arr(total + 1);
    scan_begin();                                                        // the animation scanup (library anim): the radar, the status and the log under it
    for k in 0..total {
        String name = names[k] + "";
        scan_draw(name, k, total);
        String have = tool_installed_version(dir, name);
        if have == "unknown" { have = "?"; }
        String line = scanup_line(name, have, tool_latest(vtext, name));
        results.push(line + state_tag(tool_state(name, tool_desc(list, name))));
        scan_say(line);
        String st = tool_state(name, tool_desc(list, name));
        String bw = state_dot(st);                                           // green new, red bug or obsolete, white normal
        if line.starts_with("old") && bw == "w" { bw = "y"; }               // an older version of a normal tool is installed: yellow (update)
        pic_dot(name, bw);
    }
    // the PACKAGES of cnf-pkg that bring programs (clang, rust, python, git ...): looked at like the tools (owner, 2026-12-19: scanup and search must find them)
    String pindex = pkg_fetch_index();
    String[] pk = pkg_programs(pindex);
    i64 tools_count = total;
    total = total + pk.len;
    for q in 0..pk.len {
        String[] pf = (pk[q] + "").split("|");
        String pname = pf[0] + "";
        scan_draw(pname, tools_count + q, total);
        String phave = pkg_version_here(pname);
        String pnew = pf[1] + "";
        String pline = "";
        String size_note = "  (package, download " + human_size(whole_text(pf[2] + "")) + ")";
        if phave == "" { pline = "new  " + pname + " " + pnew + size_note + "  (not installed)"; }
        else if phave == pnew { pline = "ok   " + pname + " " + phave + "  (package)"; }
        else { pline = "old  " + pname + " " + phave + " -> " + pnew + size_note; }
        String pst = tool_state(pname, "");
        results.push(pline + state_tag(pst));
        scan_say(pline);
        String pdot = state_dot(pst);
        if pline.starts_with("old") && pdot == "w" { pdot = "y"; }
        pic_dot(pname, pdot);
    }
    scan_draw("the end", total, total);
    if g_scan_live { Time::sleep_ms(300); }
    scan_end_quiet();                                                    // the picture goes, the "ting" sounds, the result is written next
    i64 ok = 0;
    i64 old = 0;
    i64 fresh = 0;
    for i in 0..results.len {
        String r = results[i];
        if r.starts_with("ok") { ok += 1; } else if r.starts_with("old") { old += 1; } else { fresh += 1; }
        if !r.starts_with("ok") || a.len > 2 { jout << r << "\n"; }
    }
    jout << map_legend() << "\n";
    jout << stg(total) << " tools and packages: " << stg(ok) << " up to date, " << stg(old) << " older than the newest, " << stg(fresh) << " not installed\n";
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
    String[] missing = arr(32);
    for i in 0..bs.len {
        String n = bs[i].trim() + "";
        if n.len == 0 || n[0] == '#' { continue; }
        if pkg_installed(n) { ready += 1; } else { missing.push(n); }
    }
    if missing.len > 0 {
        i64 irc = pkg_install_all(index, missing);                      // the missing ones and what they need: fetched together, put in place in parallel
        for i in 0..missing.len { if pkg_installed(missing[i] + "") { brought += 1; ready += 1; } else { failed += 1; } }
        if irc != 0 && failed == 0 { failed = 1; }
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
