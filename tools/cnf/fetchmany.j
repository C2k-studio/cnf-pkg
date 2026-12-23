// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// fetchmany.j: several downloads at the same time with the library cgate (Cgate::get_many: a bar for each file and one for the whole). The files wait in the folder `.pre` of
// the tools; download_one takes a file from there when the address was fetched already, so the install code does not change: it asks for its files one by one as before.

#import <anim>

String g_pre_index;                    // lines  address TAB file
bool g_pre_ready;

String prefetched(String url) {
    if !g_pre_ready { return ""; }
    String[] ls = g_pre_index.split("\n");
    for i in 0..ls.len {
        String[] w = ls[i].split("\t");
        if w.len == 2 && w[0] == url { return w[1] + ""; }
    }
    return "";
}

String pre_dir(String dir) { return dir + "/.pre"; }

// removes what was fetched and not used
void prefetch_clear(String dir) {
    String d = pre_dir(dir);
    if Dir::exists(d) {
        switch Dir::list(d) {
            Result::Ok(names): { for i in 0..names.len { Fs::remove(d + "/" + names[i]); } }
            Result::Err(e): { }
        }
        Sys::rmdir(d.c());
    }
    g_pre_index = "";
    g_pre_ready = true;
}

// fetches the addresses (at most 4 at a time); the ones that fail are not recorded: the install code fetches them by itself (and says what is wrong)
void prefetch(String[] urls0, String[] labels0, String dir) {
    if !g_pre_ready { g_pre_index = ""; g_pre_ready = true; }
    String d = pre_dir(dir);
    String[] urls = arr(urls0.len + 1);                                // what was fetched already (by an earlier call) is not fetched again
    String[] labels = arr(urls0.len + 1);
    for i in 0..urls0.len {
        String have = prefetched(urls0[i] + "");
        if have.len > 0 && Fs::exists(have) { continue; }
        urls.push(urls0[i] + "");
        labels.push(labels0[i] + "");
    }
    if urls.len < 1 { return; }
    if !make_dir(d) { return; }
    String[] tos = arr(urls.len + 1);
    for i in 0..urls.len { tos.push(d + "/" + labels[i]); }          // the name on the bar is the name of the tool
    Cgate::label("fetching " + stg(urls.len) + " files");
    Cgate::look("none");                                                // only the bars and a spinner (the radar is gone)
    Cgate::get_many(urls, tos, 8, false);                       // 8 files at a time (4 tools: each has its sums and its program)
    for i in 0..urls.len {
        if Fs::exists(tos[i] + "") { g_pre_index = g_pre_index + urls[i] + "\t" + tos[i] + "\n"; }
    }
}

// the files of the tools that are going to be installed (the checksums and the programs)
void prefetch_tools(String[] wanted, String listed_text, String dir) {
    if wanted.len < 2 { return; }
    if !g_versions_loaded { g_versions_text = tool_versions_text(dir); g_versions_loaded = true; }
    String[] urls = arr(wanted.len * 2 + 2);
    String[] labels = arr(wanted.len * 2 + 2);
    for k in 0..wanted.len {
        String name = wanted[k] + "";
        if !listed_text.contains(name + "|") { continue; }
        String ver = tool_latest(g_versions_text, name);
        if ver.len == 0 { continue; }
        String base = tools_dl() + "/" + name + "-v" + ver;
        urls.push(base + "/SHA256SUMS");
        labels.push(name + ".sums");
        urls.push(base + "/" + name);
        labels.push(name + " " + ver);
    }
    prefetch(urls, labels, dir);
}

String g_pre_seen;
// the archives of a package and of what it needs (the ones that are not here yet)
void pkg_collect(String index, String name, String[] urls, String[] labels) {
    String mark = "," + name + ",";
    if pkg_installed(name) { return; }
    if g_pre_seen.contains(mark) { return; }
    g_pre_seen = g_pre_seen + "," + name + ",";
    String line = pkg_entry(index, name);
    if line.len == 0 { return; }
    String[] f = line.split("|");
    if f.len < 4 { return; }
    String[] deps = f[3].split(",");
    for i in 0..deps.len { if deps[i].len > 0 { pkg_collect(index, deps[i] + "", urls, labels); } }
    urls.push(f[1] + "");
    labels.push(name + "");
}

// the lines that a scan says (cnf update, scanup): one function, so that every command writes them the same way
void scan_say(String line) { jout << line << "\n"; }

// the archives of packages (and of what they need) that are not here yet, fetched together with the scene combo: used before cnf install NAME and cnf update of packages
void pkg_prefetch(String index, String[] names) {
    String[] urls = arr(16);
    String[] labels = arr(16);
    g_pre_seen = ",";
    for i in 0..names.len { pkg_collect(index, names[i] + "", urls, labels); }
    prefetch(urls, labels, default_bin_dir());
}

// the packages (and what they need) in the order of the dependencies, the ones that are not here yet; a name that is not in the index says so and gives 1
i64 pkg_closure(String index, String name, String[] order) {
    String mark = "," + name + ",";
    if pkg_installed(name) { return 0; }
    if g_pre_seen.contains(mark) { return 0; }
    g_pre_seen = g_pre_seen + mark;
    String line = pkg_entry(index, name);
    if line.len == 0 { if !g_pkg_quiet_missing { err("cnf: there is nothing called " + name + " (cnf search WORD)\n"); } return 1; }
    String[] f = line.split("|");
    if f.len < 4 { return 0; }
    String[] deps = f[3].split(",");
    for i in 0..deps.len { if deps[i].len > 0 { if pkg_closure(index, deps[i] + "", order) != 0 { return 1; } } }
    order.push(name + "");
    return 0;
}

// the install of packages AT THE SAME TIME (owner, 2026-12-15: "the install takes very long, it should be parallel too"): the archives are fetched together (the scene combo), then
// up to 4 packages are checked, unpacked and recorded in parallel (a child process for each: the order of the files does not matter, every package is in place at the end).
// The spinner says how many are left; each package is told when it is in place.
i64 pkg_install_all(String index, String[] names) {
    String[] order = arr(16);
    g_pre_seen = ",";
    for i in 0..names.len { if pkg_closure(index, names[i] + "", order) != 0 { return 1; } }
    if order.len == 0 { return 0; }
    String[] urls = arr(order.len + 1);
    String[] labels = arr(order.len + 1);
    for i in 0..order.len {
        String[] f = pkg_entry(index, order[i] + "").split("|");
        if f.len >= 2 { urls.push(f[1] + ""); labels.push(order[i] + ""); }
    }
    prefetch(urls, labels, default_bin_dir());
    make_dir(pkg_state());
    i64 total = order.len;
    i64 jobs = 4;
    if total < jobs { jobs = total; }
    i64[] pids = arr(total + 1);
    for i in 0..total { pids.push(0); }
    i64 next = 0;
    i64 running = 0;
    i64 finished = 0;
    i64 failed = 0;
    Busy::start("unpacking " + stg(total) + " packages");
    while finished < total {
        while running < jobs && next < total {
            i64 pid = Sys::fork();
            if pid == 0 {
                g_pkg_child = true;
                i64 rc = pkg_install(index, order[next] + "", 0);
                Sys::exit(rc);
            }
            if pid < 0 { failed += 1; finished += 1; next += 1; continue; }
            pids[next] = pid;
            running += 1;
            next += 1;
        }
        Time::sleep_ms(40);
        for k in 0..next {
            if pids[k] <= 0 { continue; }
            i64 st = 0;
            i64 r = Sys::try_wait(pids[k], @st);
            if r != pids[k] { continue; }
            pids[k] = 0 - 1;
            running -= 1;
            finished += 1;
            String[] f = pkg_entry(index, order[k] + "").split("|");
            String words = "";
            if f.len >= 6 { words = size_words(f[4].to_int(), f[5].to_int()); }
            if words.len > 0 { words = "  (" + words + ")"; }
            Busy::done();
            if ((st >> 8) & 255) == 0 { jout << "cnf: " << order[k] << " " << f[0] << words << "\n"; }
            else { failed += 1; err("cnf: " + order[k] + " could not be installed\n"); }
            if finished < total { Busy::start("unpacking: " + stg(total - finished) + " left"); }
        }
    }
    Busy::done();
    if finished > 0 { g_installed_any = true; }
    if failed > 0 { return 1; }
    return 0;
}

// a key within `ms` milliseconds (-1: none)
i64 key_poll(i64 ms) {
    char pfd[8];
    i64^ q = (i64^)@pfd;
    q[0] = 0 | (1 << 32);
    char ts[16];
    i64^ t = (i64^)@ts;
    t[0] = ms / 1000;
    t[1] = (ms % 1000) * 1000000;
    i64 r = Sys::ppoll(@pfd, 1, @ts);
    if r <= 0 { return 0 - 1; }
    char b[2];
    i64 n = Sys::read(0, @b, 1);
    if n <= 0 { return 0 - 2; }
    return b[0] & 255;
}

bool lock_ask(String question) {
    if g_yes || g_agreed || Sys::isatty(0) != 0 { return person_agrees(question); }
    // no radar (owner, 2026-12-22): the question stays, in red, and ONE key answers it (y goes on; n, Esc, Enter, Ctrl-C do not); in a pipe, or with NO_COLOR, it is a line
    String no_colour = env_or("NO_COLOR", "");
    if Sys::isatty(1) != 0 || no_colour != "" { return person_agrees(question); }
    if !Term::raw_on() { return person_agrees(question); }
    jout << "\x1b[91m" << question << " [y/n] \x1b[0m";
    bool answer = false;
    bool done = false;
    while !done {
        i64 key = key_poll(70);
        if key == 'y' || key == 'Y' { answer = true; done = true; }
        else if key == 'n' || key == 'N' || key == 27 || key == 3 || key == 13 || key == 10 || key == 0 - 2 { done = true; }
    }
    Term::raw_off();
    if answer { jout << "y\n"; } else { jout << "n\n"; }
    return answer;
}

// the key of the colours of the map (green new, white normal, red bug or obsolete, yellow an older version is installed)
String map_legend() {
    return "new / normal / bug or obsolete / older version installed";
}
