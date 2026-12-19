// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// bugs.j: `cnf scanbug` and `cnf report` (owner, 2026-12-19): the programs are TESTED for bugs and the result goes to a log of its own; a report by hand goes to the same log.
// The log is ~/.local/share/cnf/bugs.log, one line:  EPOCH|TOOL|VERSION|CHECK|RESULT|TEXT   (CHECK: version, help, words, report; RESULT: ok, fail, open).
// cnf scanup reads it (together with pack/status.txt of cnf-pkg) and paints the dot of a tool that failed red: a tool is told "bug" by the latest scan of ITS version or by a report of its version;
// a new version starts clean.

String g_bugs_text;
bool g_bugs_ready;

String bugs_log_path() {
    return env_or("HOME", ".") + "/.local/share/cnf/bugs.log";
}

String bugs_text() {
    if g_bugs_ready { return g_bugs_text; }
    g_bugs_ready = true;
    g_bugs_text = "";
    switch Fs::read_text(bugs_log_path()) {
        Result::Ok(t): { g_bugs_text = t + ""; }
        Result::Err(e): { }
    }
    return g_bugs_text;
}

// one line more in the log
void bugs_log(String tool, String ver, String check, String result, String text) {
    String clean = text.replace("|", " ").replace("\n", " ").replace("\r", " ");
    if clean.len > 200 { clean = clean.slice(0, 200) + ""; }
    String line = stg(Time::now_ms() / 1000) + "|" + tool + "|" + ver + "|" + check + "|" + result + "|" + clean + "\n";
    String old = bugs_text();
    String dir = env_or("HOME", ".") + "/.local/share/cnf";
    Dir::make_all(dir);
    Fs::write_text(bugs_log_path(), old + line);
    g_bugs_text = old + line;
}

// what is wrong with a tool in the log ("" when nothing): the failures of the latest look at this version, and the reports of this version that are still open
String bugs_state(String name, String ver) {
    String[] ls = bugs_text().split("\n");
    String[] checks = arr(4);                       // the checks that were seen, newest wins
    String[] results = arr(4);
    String[] texts = arr(4);
    String report = "";
    for i in 0..ls.len {
        String[] f = (ls[i] + "").split("|");
        if f.len < 6 { continue; }
        if f[1] != name || f[2] != ver { continue; }
        String check = f[3] + "";
        if check == "report" { if f[4] == "open" { report = f[5] + ""; } continue; }
        bool seen = false;
        for k in 0..checks.len { if checks[k] == check { results[k] = f[4] + ""; texts[k] = f[5] + ""; seen = true; } }
        if !seen { checks.push(check); results.push(f[4] + ""); texts.push(f[5] + ""); }
    }
    for k in 0..checks.len { if results[k] == "fail" { return checks[k] + ": " + texts[k]; } }
    if report.len > 0 { return "reported: " + report; }
    return "";
}

// the names of the tools that cnf put in the bin folder (the mark  .NAME.version)
String[] bugs_installed(String dir) {
    String[] out = arr(16);
    switch Dir::list(dir) {
        Result::Ok(names): {
            for i in 0..names.len {
                String n = names[i] + "";
                if n.starts_with(".") && n.ends_with(".version") && n.len > 9 { out.push(n.slice(1, n.len - 8) + ""); }
            }
        }
        Result::Err(e): { }
    }
    return out;
}

// the program is run with the word, no keyboard, 10 seconds at most; the answer is its output and, on the last line, rc=N
String bugs_run(String bin, String word) {
    String[] a = arr(6);
    a.push("-c"); a.push("timeout 10 \"$0\" \"$1\" </dev/null 2>&1; echo \"rc=$?\""); a.push(bin + ""); a.push(word + "");
    switch Proc::output("sh", a) {
        Result::Ok(t): { return t + ""; }
        Result::Err(e): { return "rc=127"; }
    }
    return "rc=127";
}

i64 bugs_rc(String out) {
    String[] ls = out.trim().split("\n");
    String last = ls[ls.len - 1] + "";
    if !last.starts_with("rc=") { return 0 - 1; }
    i64 v = 0 - 1;
    switch Num::parse_int(last.slice(3, last.len) + "") { Result::Ok(x): { v = x; } Result::Err(e): { } }
    return v;
}

bool bugs_crash(String out) { return out.contains("panic:") || out.contains("uncaught exception") || out.contains("Segmentation fault"); }

// the checks of one tool; each failed check is written in the log and told; returns the number of failures
i64 bugs_check_tool(String dir, String name, String ver) {
    i64 bad = 0;
    String bin = dir + "/" + name;
    String o1 = bugs_run(bin, "--version");
    String[] o1l = o1.split("\n");
    String first = o1l[0] + "";
    String prefix = name + " ";
    bool says_name = first.starts_with(prefix);
    if bugs_rc(o1) == 0 && says_name && !bugs_crash(o1) { bugs_log(name, ver, "version", "ok", ""); }
    else { bugs_log(name, ver, "version", "fail", "--version says: " + first); bad += 1; }
    String o2 = bugs_run(bin, "--help");
    if bugs_rc(o2) == 0 && !bugs_crash(o2) { bugs_log(name, ver, "help", "ok", ""); }
    else { bugs_log(name, ver, "help", "fail", "--help ends with rc " + stg(bugs_rc(o2))); bad += 1; }
    String o3 = bugs_run(bin, "--words");
    i64 rc3 = bugs_rc(o3);
    if bugs_crash(o3) { bugs_log(name, ver, "words", "fail", "--words crashes"); bad += 1; }
    else if rc3 == 124 { bugs_log(name, ver, "words", "fail", "--words does not answer in 10 s"); bad += 1; }
    else { bugs_log(name, ver, "words", "ok", ""); }
    return bad;
}

// cnf scanbug [NAME...]: every installed tool (or the ones named) is tested; the radar shows it (green: nothing found, red: a bug); the result is in the log
i64 cmd_scanbug(String[] a) {
    String dir = default_bin_dir();
    String[] names = arr(16);
    if a.len > 2 { for i in 2..a.len { names.push(a[i] + ""); } }
    else { names = bugs_installed(dir); }
    if names.len == 0 { jout << "scanbug: no tool of cnf is installed here (cnf install NAME)\n"; return 0; }
    String ids = "";
    scan_begin();
    g_pic_verb = "testing";
    i64 total = names.len;
    i64 bugs = 0;
    for k in 0..total {
        String name = names[k] + "";
        scan_draw(name, k, total);
        String ver = tool_installed_version(dir, name);
        if ver.len == 0 { scan_say(name + ": not installed"); continue; }
        i64 bad = bugs_check_tool(dir, name, ver);
        if bad > 0 { bugs += 1; pic_dot(name, "r"); scan_say("BUG   " + name + " " + ver + "  (" + stg(bad) + " check(s) failed)"); }
        else { pic_dot(name, "g"); scan_say("ok    " + name + " " + ver); }
    }
    scan_draw("the end", total, total);
    if g_scan_live { Time::sleep_ms(300); }
    scan_end();
    jout << "scanbug: " << stg(total) << " tools tested, " << stg(bugs) << " with a bug.   log: " << bugs_log_path() << "\n";
    if bugs > 0 { jout << "cnf scanup shows them red; cnf report TOOL \"what is wrong\" tells the makers\n"; return 1; }
    return 0;
}

// cnf report TOOL TEXT...: a bug seen by a person: it goes into the log and the text of an issue is written (NOTHING is sent: the command for it is shown)
i64 cmd_report(String[] a) {
    if a.len < 4 { err("cnf: cnf report TOOL \"what is wrong\"\n"); return 2; }
    String name = a[2] + "";
    String dir = default_bin_dir();
    String ver = tool_installed_version(dir, name);
    if ver.len == 0 { ver = "-"; }
    String text = "";
    for i in 3..a.len { if text.len > 0 { text = text + " "; } text = text + a[i]; }
    bugs_log(name, ver, "report", "open", text);
    String title = name + " " + ver + ": " + text;
    if title.len > 70 { title = title.slice(0, 70) + ""; }
    jout << "reported: " << name << " " << ver << " (in " << bugs_log_path() << ")\n\n";
    jout << "The text of an issue for the makers (nothing was sent):\n";
    jout << "  title: " << title << "\n";
    jout << "  tool:  " << name << " " << ver << "\n";
    jout << "  what:  " << text << "\n\n";
    jout << "To send it:  gh issue create --repo C2k-studio/cnf-pkg --title \"" << title.replace("\"", "'") << "\" --body \"" << text.replace("\"", "'") << " (" << name << " " << ver << ")\"\n";
    return 0;
}
