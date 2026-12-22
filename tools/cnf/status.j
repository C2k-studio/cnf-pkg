// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// status.j: the state of a tool for the results of a search and of scanup (owner, 2026-12-15): new, stuck or too old to use or with a bug, normal.
// The data: pack/status.txt of cnf-pkg (NAME|new|EXPIRY_EPOCH|text, NAME|bug|text, NAME|dead|text); a tool whose description begins with "Old name" or "(" is dead by itself.

String g_status_text;
bool g_status_ready;

// the file is read once in a run ("" when it cannot be read: then every tool is normal, except the ones that say they are old)
String status_text() {
    if g_status_ready { return g_status_text; }
    g_status_ready = true;
    g_status_text = "";
    String f = default_bin_dir() + "/.status.look";
    g_mute = true;
    bool got = download(bust(tools_raw() + "/pack/status.txt"), f, true);
    g_mute = false;
    if got {
        switch Fs::read_text(f) {
            Result::Ok(t): { g_status_text = t + ""; }
            Result::Err(e): { }
        }
        Fs::remove(f);
    }
    return g_status_text;
}

// "new|text", "bug|text", "dead|text" or "" (normal)
String tool_state(String name, String desc) {
    String[] ls = status_text().split("\n");
    for i in 0..ls.len {
        String l = ls[i] + "";
        if l.len == 0 || l[0] == '#' { continue; }
        String[] p = l.split("|");
        if p.len < 3 { continue; }
        String who = p[0] + "";
        if who != name { continue; }
        String kind = p[1] + "";
        if kind == "new" && p.len >= 4 {
            i64 until = 0;
            switch Num::parse_int(p[2] + "") { Result::Ok(v): { until = v; } Result::Err(e): { } }
            if until * 1000 > Time::now_ms() { return "new|" + p[3]; }
            continue;
        }
        if kind == "bug" || kind == "dead" { return kind + "|" + p[2]; }
    }
    if desc.starts_with("Old name") || desc.starts_with("Moved to") || desc.starts_with("(") { return "dead|" + desc; }
    String here = tool_installed_version(default_bin_dir(), name);                  // a bug found HERE (cnf scanbug) or reported by the person, for the version that is installed
    if here.len > 0 { String found = bugs_state(name, here); if found.len > 0 { return "bug|" + found; } }
    return "";
}

// the tag after a result: [new], [bug: text], [old: text]; "" for a normal tool
String state_tag(String state) {
    if state.len == 0 { return ""; }
    String[] p = state.split("|");
    String kind = p[0] + "";
    String text = "";
    if p.len >= 2 { text = p[1] + ""; }
    if kind == "new" { return " [new]"; }
    String word = "BUG";
    if kind == "dead" { word = "OLD"; }
    return " [" + word.lower() + ": " + text + "]";
}
