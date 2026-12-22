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
    Cgate::look(download_look());                                       // what moves over the bars: radar (the default: the radar turns, a dot for each file, the bars under it), none (only the bars and a spinner), satellite, wave, stream, radar (library anim + cgate)
    if g_radar_t0 > 0 { Cgate::radar_from(Time::now_ms() - g_radar_t0); }
    Cgate::hold(g_hold_pid);                                           // the radar of the question goes on turning until get_many draws its own (the same sweep)
    g_hold_pid = 0;
    Cgate::get_many(urls, tos, 4, false);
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

// ---- the picture of an install (library anim, like cnf scanup): a radar sweeps, a green dot for each tool that is in place, a bar and the name that is next; it is drawn
// between the items, over its last picture, and taken away before the install writes its own lines, so those stay on the screen. Not on a terminal: nothing.

bool pic_live() {
    if true { return false; }                                            // the radar is off (owner, 2026-12-22: "only the [ ] bar, take the radar out and its sound"): no picture, only the bars of Cgate and the lines
    String nc = env_or("NO_COLOR", "");
    if Sys::isatty(1) != 0 || nc != "" { return false; }
    i64 rows = Term::rows();
    if rows > 0 && rows < 26 { return false; }                      // a screen with few lines (the keyboard is up): the radar page (up to 22 lines) would scroll and every frame would stay on the screen (owner, 2026-12-19: a long trail of radars); only the bars then
    return true;
}

// THE PICTURE LIVES UNDER ONE RULE (owner, 2026-12-21: "the frame stays on the screen, it is not smooth"): after every frame the cursor is back at the TOP of the picture, so the
// next frame, the end of the picture and the writers that share the place (the radar that turns while cnf works, the bars of Cgate) never count lines: a frame is drawn from
// the top, what is left of a longer frame is cleared with ESC[J, and taking the picture away is only ESC[J. (Before, each frame went up by the HEIGHT OF THE LAST FRAME as
// the program had counted it: one frame drawn without that count, or a height that was wrong by a line, left the top of the picture on the screen for good.)
i64 nl_count(String t) {
    i64 n = 0;
    for i in 0..t.len { if t[i] == '\n' { n += 1; } }
    return n;
}

void pic_erase() {
    if g_pic_lines > 0 { jout << Anim::glow_on() << "\x1b[J"; g_pic_lines = 0; }
}

// draws a frame OVER the last one, without clearing the screen first (erase-then-draw made the radar blink): up to the top of the old picture, every line is written
// over the old one with a clear to the end of its line, and what is left of a longer old picture is cleared at the end
void pic_put(String text, i64 lines) {
    String body = text.replace("\n", "\x1b[K\n");
    i64 rows = nl_count(text);                                                  // the lines that are really written (the `lines` of the caller is only a flag that a picture is there)
    String f = Anim::glow_off() + body + "\x1b[J";                              // the whole frame in ONE write (owner, 2026-12-20: "run it as one chunk")
    if rows > 0 { f = f + "\x1b[" + stg(rows) + "A"; }                          // and the cursor is back at the top of the picture
    jout << f;
    g_pic_lines = lines;
    if g_pic_lines < 1 { g_pic_lines = 1; }
    radar_tick_sound();
}
// a quiet blip once a turn of the sweep (owner, 2026-12-15: "the sound of the radar while it spins"); never in a pipe (Sfx::play checks that itself)
void radar_tick_sound() {
    i64 t = Time::now_ms() - g_pic_t0;
    i64 turn = t / Anim::turn_ms() + 1;
    if turn != g_pic_tick_at { g_pic_tick_at = turn; if Sfx::real() { Sfx::play("radar_tick"); } }
}

// the first picture of a run
void pic_start() { pic_init(); pic_erase(); g_pic_t0 = Time::now_ms(); if g_radar_t0 > 0 { g_pic_t0 = g_radar_t0; } g_pic_list = ""; g_pic_verb = ""; }

// the width of the screen (the pictures must never write a line that is wider: it wraps, the picture gets taller than the count and the frames pile up)
i64 pic_cols() {
    i64 c = Term::cols();
    if c < 20 { c = 70; }
    return c;
}

bool g_pic_init;
// the strings of the picture are null until they are set: every function that reads them calls this first (a single install has no pic_start)
void pic_init() {
    if g_pic_init { return; }
    g_pic_init = true;
    g_pic_list = "";
    g_pic_verb = "";
    g_scan_log = "";
}

// a dot for a tool (a new colour for a name that has a dot already: a yellow one turns green when the tool is brought up to date)
void pic_dot(String name, String colour_word) {
    pic_init();
    String[] es = g_pic_list.split(";");
    String out = "";
    bool had = false;
    for i in 0..es.len {
        String e = es[i] + "";
        if e.len == 0 { continue; }
        if e.starts_with(name + ":") { e = name + ":" + colour_word; had = true; }
        if out.len > 0 { out = out + ";"; }
        out = out + e;
    }
    if !had { if out.len > 0 { out = out + ";"; } out = out + name + ":" + colour_word; }
    g_pic_list = out;
}

// where the dots are (the place follows from the name: the same on every run)
String pic_blips() {
    pic_init();
    String[] es = g_pic_list.split(";");
    String out = "";
    for i in 0..es.len {
        String[] p = (es[i] + "").split(":");
        if p.len < 2 { continue; }
        String name = p[0] + "";
        i64 hv = 7;
        for ci in 0..name.len { hv = (hv * 31 + (name[ci] & 255)) % 100000; }
        i64 ring = 3 + hv % 8;
        i64 ang = (hv / 8) % 360;
        i64 bdx = (ring * Anim::sin1000(ang)) / 1000;
        i64 bdy = 0 - (ring * 5 / 10 * Anim::cos1000(ang)) / 1000;
        if out.len > 0 { out = out + ";"; }
        out = out + stg(bdx) + " " + stg(bdy) + " " + (p[1] + "");
    }
    return out;
}

// three frames of the sweep with the name that is next; ends with the picture taken away
void pic_show(String next, i64 done, i64 total) {
    if !pic_live() { return; }
    String shown = g_scan_log;                                              // the log of what was installed stays UNDER the radar (owner, 2026-12-19); the radar is not taken away between the items
    if shown.len > 0 { shown = shown.slice(0, shown.len - 1) + ""; }
    for f in 0..3 {
        i64 t = Time::now_ms() - g_pic_t0;
        String pic = Anim::scanup_fit(t, 23, 11, pic_blips(), g_pic_verb + " " + next, done, total, shown, pic_cols());
        pic_put(pic, Anim::scanup_lines(11, shown));
        Time::sleep_ms(70);
    }
}

// the install is over: the radar goes, the log (the lines "installed X") stays on the screen
void pic_finish() {
    if g_pic_lines > 0 { pic_erase(); }
    if g_scan_log.len > 0 { jout << g_scan_log; g_scan_log = ""; }
}

// cnf search WORD: the SAME animation as cnf scanup (radar, a dot for each tool, the status and the log under it): the entries that fit are the log; then the picture goes, a "ting" sounds
// and the result is written (the log is not written twice)
void search_picture(String[] ls0, String word, bool as_group) {
    if !pic_live() { return; }
    String[] ls = arr(ls0.len + 64);                                         // a copy: the packages are added here, not to the list of the caller
    for c0 in 0..ls0.len { ls.push(ls0[c0] + ""); }
    if !as_group && word.len > 0 {                                          // the packages of cnf-pkg (clang, rust, python ...) are searched too: lines  name|description|packages
        String[] pk = pkg_programs(pkg_fetch_index());
        for q in 0..pk.len {
            String[] pf = (pk[q] + "").split("|");
            ls.push(pf[0] + "|package " + pf[1] + ", download " + human_size(whole_text(pf[2] + "")) + "|packages");
        }
    }
    scan_begin();
    g_scan_hit_sound = false;
    i64 total = ls.len;
    i64 nfound = 0;
    String names = "";
    for i in 0..ls.len {
        String[] p = ls[i].split("|");
        if ls[i].len == 0 || p.len < 2 { continue; }
        String low = ls[i].lower();
        bool hit = low.contains(word);
        if word.len == 0 { hit = true; }                                          // cnf search: everything
        if as_group { String grp = ""; if p.len >= 3 { grp = p[2].lower() + ""; } hit = grp == word; }       // cnf search media: the tools of the group
        String st = tool_state(p[0] + "", p[1] + "");
        if hit && !g_scan_hit_sound { g_scan_hit_sound = true; if Sfx::real() { Sfx::play("target_acquired"); } }          // the first thing found: a sound (in the app)
        if hit { pic_dot(p[0] + "", state_dot(st)); scan_say("found  " + p[0] + state_tag(st)); nfound += 1; if nfound <= 14 { if names.len > 0 { names = names + ", "; } names = names + p[0]; } }
        if i % 3 == 2 || i + 1 == total { scan_draw("for " + word, i + 1, total); }
    }
    scan_draw("for " + word, total, total);
    Time::sleep_ms(250);
    scan_end_quiet();
    if nfound > 0 {                                                            // what the scan found, in one line (then the list with the descriptions)
        String more = "";
        if nfound > 14 { more = ", ..."; }
        jout << "the scan found " << stg(nfound) << " of " << stg(total) << ": " << names << more << "\n" << map_legend() << "\n\n";
    }
}

// ---- the animation "scanup" while the tools are looked at (cnf update, cnf scanup): the radar, a dot for each tool (green: the newest, yellow: older), the log of what is found
// under it. The lines that the code says (scan_say) wait in the log and are written when the picture is gone, so they stay on the screen.
// a sound of the library animsfx (in the app cmf a real tone; on a plain terminal only the end rings the bell); never a sound in a pipe
void scan_sound(String name) {
    if !g_scan_live && !pic_live() { return; }
    if name == "radar_ping" { g_ping_played = true; }
    Sfx::play(name);
}

void scan_begin() {
    pic_init(); pic_start(); g_scan_log = ""; g_scan_live = pic_live();
    // no sound at the start of a scan (the sweep sounded like music played backwards, owner 2026-12-15); the end of the scan has its ping
}

void scan_say(String line) {
    if g_scan_live { g_scan_log = g_scan_log + line + "\n"; } else { jout << line << "\n"; }
}

// one frame before the tool `name` (done of total looked at)
void scan_draw(String name, i64 done, i64 total) {
    if !g_scan_live { return; }
    i64 t = Time::now_ms() - g_pic_t0;
    String shown = g_scan_log;
    if shown.len > 0 { shown = shown.slice(0, shown.len - 1) + ""; }
    pic_put(Anim::scanup_fit(t, 23, 11, pic_blips(), "looking at " + name, done, total, shown, pic_cols()), Anim::scanup_lines(11, shown));          // over the last one: no blink
    Time::sleep_ms(30);
}

// the picture goes, the lines stay; a "ting" says that the scan is done (the bell of the terminal: the app plays a tone, `cmf set bell off` for none)
void scan_end() {
    if !g_scan_live { return; }
    pic_erase();
    jout << g_scan_log;
    g_scan_log = "";
    g_scan_live = false;
    scan_sound("radar_ping");
}

// the picture goes and the log goes with it (the tool writes its own result), the "ting" sounds
void scan_end_quiet() {
    if !g_scan_live { return; }
    pic_erase();
    g_scan_log = "";
    g_scan_live = false;
    scan_sound("radar_ping");
}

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

// THE QUESTION WHILE THE RADAR SPINS (owner, 2026-12-15: "keep it spinning, ask y/n, stop when the person has answered"): the scan is done, a "ting" sounds, the radar goes on
// sweeping with the list under it and the question below; y installs, n (or Esc, Enter) does not; then the picture goes and the list and the answer stay on the screen.
// Without a terminal, with -y, or when the scan was not drawn: the plain question.
bool scan_ask(String question, i64 found) {
    String shown = g_scan_log;
    if shown.len > 0 { shown = shown.slice(0, shown.len - 1) + ""; }
    bool live = g_scan_live;
    if live { scan_sound("radar_ping"); }                                 // the scan is done
    bool yes = satellite_ask(question, shown);
    if live {
        pic_erase();
        jout << g_scan_log;                                              // the list of what was found stays on the screen
        g_scan_log = "";
        g_scan_live = false;
        String ans = "n";
        if yes { ans = "y"; }
        jout << question << " [y/n] " << ans << "\n";
    }
    return yes;
}

// THE QUESTION WITH THE RADAR THAT LOCKS ON (owner, 2026-12-19: "no satellite in the download: the radar turns; when the target is found it locks on; a RED warning asks whether to install;
// y: a progress bar and a spinner, and the end"). The radar sweeps; after a moment the target is LOCKED (a RING on every dot, green: it can be installed, red: broken; the sound target_lock; the words TARGET LOCKED); under it the list
// (`above`) and the question in red [y/n]. y goes on, n / Esc / Enter does not. Without a terminal, with -y, or when the screen cannot be used: the plain question. The picture is taken
// away when it is answered; writing the list and the answer is the job of the caller (scan_ask) or of this function.
bool satellite_ask(String question, String above) { return lock_ask(question, above); }

// between y and the first picture of the download there is work with the network (the lists of versions): the radar keeps turning meanwhile, in a process of its own
// that writes whole frames (one write each) and ends when the parent ends or says so (pic_hold_stop)
void pic_hold_start(String blips) {
    if !pic_live() || g_radar_t0 == 0 || g_hold_pid != 0 { return; }
    i64 parent = Sys::call(172, 0, 0, 0, 0, 0, 0);
    i64 pid = Sys::fork();
    if pid < 0 { return; }
    if pid == 0 {
        while true {
            if Sys::call(173, 0, 0, 0, 0, 0, 0) != parent { Sys::exit(0); }
            i64 cw = pic_cols();
            String r = Anim::scanup_fit(Time::now_ms() - g_radar_t0, 23, 11, blips, "", 0, 0, "", cw);
            String[] rl = r.split("\n");
            String page = "";
            for i in 0..11 { page = page + rl[i] + "\x1b[K\n"; }
            page = page + Anim::fit("  \x1b[1;92minstalling...\x1b[0m", cw + 12) + "\x1b[K\n\x1b[12A";
            Sys::write(1, page.c(), page.len);
            Sys::sleep_ms(60);
        }
    }
    g_hold_pid = pid;
}

bool lock_ask(String question, String above) {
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

// the question with the radar of the old days: no longer reached (pic_live is off); kept until the pictures are taken out of the file
bool lock_ask_radar(String question, String above) {
    i64 t0 = Time::now_ms();
    String[] ls = above.split("\n");
    i64 n = ls.len;
    if above.len == 0 { n = 0; }
    i64 from = n - 6;
    if from < 0 { from = 0; }
    String list = "";
    for i in from..n { list = list + Anim::fit("  " + ls[i], pic_cols() - 1) + "\n"; }
    i64 lines = 11 + 1 + (n - from) + 1;
    bool locked = false;
    bool yes = false;
    bool decided = false;
    while !decided {
        i64 t = Time::now_ms() - t0;
        i64 cw = pic_cols();
        String blips = pic_blips();
        String status = "  looking for the target...";
        if t > 1400 {
            if !locked { locked = true; if Sfx::real() { Sfx::play("target_lock"); } }
            bool[] reds = arr(1);
            String ringed = pic_blips_locked(reds);
            if ringed.len > 0 { blips = ringed; }                         // a ring on every dot: green it can be installed, red it is broken
            if reds.len > 0 { status = "  \x1b[1;91mTARGET LOCKED: broken\x1b[0m   (green ring: can be installed, red ring: broken)"; }
            else { status = "  \x1b[1;92mTARGET LOCKED\x1b[0m   (green ring: it can be installed)"; }
        }
        String radar = Anim::scanup_fit(t, 23, 11, blips, "", 0, 0, "", cw);
        String[] rl = radar.split("\n");
        String pic = "";
        for i in 0..11 { pic = pic + rl[i] + "\n"; }
        pic = pic + Anim::fit(status, cw + 12) + "\n" + list;
        pic = pic + "\x1b[91m" + Anim::fit("  " + question + " [y/n] ", cw - 1) + "\x1b[0m\n";          // the warning is red
        pic_put(pic, lines);
        i64 k = key_poll(70);
        if k == 'y' || k == 'Y' { yes = true; decided = true; }
        else if k == 'n' || k == 'N' || k == 27 || k == 3 || k == 13 || k == 10 || k == 0 - 2 { decided = true; }
    }
    Term::raw_off();
    if yes && g_pic_lines > 0 {
        // y: no blank screen between the question and the download (owner: "smooth"): the page is drawn once more with the radar only (the list and the red question go),
        // then the cursor goes back to the top of the page WITHOUT clearing: the radar of the download is drawn over this one in the same place
        i64 cw2 = pic_cols();
        bool[] reds2 = arr(1);
        String blips2 = pic_blips_locked(reds2);
        String radar2 = Anim::scanup_fit(Time::now_ms() - t0, 23, 11, blips2, "", 0, 0, "", cw2);
        String[] rl2 = radar2.split("\n");
        String page2 = "";
        for i in 0..11 { page2 = page2 + rl2[i] + "\n"; }
        page2 = page2 + Anim::fit("  \x1b[1;92minstalling...\x1b[0m", cw2 + 12) + "\n";
        pic_put(page2, 12);                                           // the cursor is back at the top of the page
        g_pic_lines = 0;
        g_radar_t0 = t0;
        pic_hold_start(blips2);
        return true;
    }
    pic_erase();
    return yes;
}

// the blips when the target is LOCKED (owner, 2026-12-19: "not a cross: a circle on the radar, by colour: green found, red broken; green on the dot means it can be installed"):
// every dot gets a ring (the letter O) in green (it can be installed) or red (it is broken or obsolete)
String pic_blips_locked(bool[] any_red) {
    pic_init();
    String[] es = g_pic_list.split(";");
    String out = "";
    for i in 0..es.len {
        String[] p = (es[i] + "").split(":");
        if p.len < 2 { continue; }
        String name = p[0] + "";
        i64 hv = 7;
        for ci in 0..name.len { hv = (hv * 31 + (name[ci] & 255)) % 100000; }
        i64 ring = 3 + hv % 8;
        i64 ang = (hv / 8) % 360;
        i64 bdx = (ring * Anim::sin1000(ang)) / 1000;
        i64 bdy = 0 - (ring * 5 / 10 * Anim::cos1000(ang)) / 1000;
        String colour = "g";
        String want = p[1] + "";
        if want == "r" { colour = "r"; any_red.push(true); }
        if out.len > 0 { out = out + ";"; }
        out = out + stg(bdx) + " " + stg(bdy) + " " + colour + " O";
    }
    return out;
}

// the key of the colours of the map (green new, white normal, red bug or obsolete, yellow an older version is installed)
String map_legend() {
    if pic_live() { return "\x1b[92m●\x1b[0m new   \x1b[97m●\x1b[0m normal   \x1b[91m●\x1b[0m bug or obsolete   \x1b[93m●\x1b[0m older version installed"; }
    return "new / normal / bug or obsolete / older version installed";
}

// the look of a download (owner, 2026-12-19: no satellite by default): none (default: the bars and a spinner), satellite, wave, stream, radar (the combo) or none (only the bars); CNF_LOOK chooses
String download_look() {
    if true { return "none"; }                                           // the radar is off (owner, 2026-12-22): only the bars
    if !pic_live() { return "none"; }
    String l = env_or("CNF_LOOK", "radar");
    if l == "satellite" || l == "wave" || l == "stream" || l == "radar" || l == "none" { return l; }
    String known = Anim::scenes() + "";
    if known.contains(l) { return l; }                                   // any scene of the library anim: rocket, orbit, fireworks, ecg, helix ...
    return "radar";
}
