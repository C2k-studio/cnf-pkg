// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// fetchmany.j: several downloads at the same time with the library cgate (Cgate::get_many: a bar for each file and one for the whole). The files wait in the folder `.pre` of
// the tools; download_one takes a file from there when the address was fetched already, so the install code does not change: it asks for its files one by one as before.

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
void prefetch(String[] urls, String dir) {
    if urls.len < 2 { return; }
    prefetch_clear(dir);
    String d = pre_dir(dir);
    if !make_dir(d) { return; }
    String[] tos = arr(urls.len + 1);
    for i in 0..urls.len { tos.push(d + "/" + stg(i)); }
    Cgate::label("fetching " + stg(urls.len) + " files");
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
    for k in 0..wanted.len {
        String name = wanted[k] + "";
        if !listed_text.contains(name + "|") { continue; }
        String ver = tool_latest(g_versions_text, name);
        if ver.len == 0 { continue; }
        String base = tools_dl() + "/" + name + "-v" + ver;
        urls.push(base + "/SHA256SUMS");
        urls.push(base + "/" + name);
    }
    prefetch(urls, dir);
}

String g_pre_seen;
// the archives of a package and of what it needs (the ones that are not here yet)
void pkg_collect(String index, String name, String[] urls) {
    String mark = "," + name + ",";
    if pkg_installed(name) { return; }
    if g_pre_seen.contains(mark) { return; }
    g_pre_seen = g_pre_seen + "," + name + ",";
    String line = pkg_entry(index, name);
    if line.len == 0 { return; }
    String[] f = line.split("|");
    if f.len < 4 { return; }
    String[] deps = f[3].split(",");
    for i in 0..deps.len { if deps[i].len > 0 { pkg_collect(index, deps[i] + "", urls); } }
    urls.push(f[1] + "");
}
