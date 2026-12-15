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
        if live {
            log.push(line);
            if shown > 0 { jout << "\x1b[" << stg(shown) << "A\x1b[J"; }      // up to the top of the picture, clear it
            i64 t = Time::now_ms() - t0;
            String pic = Anim::radar(t, 1600, w, h, "6 -2;-5 3;3 4;-2 -3");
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
