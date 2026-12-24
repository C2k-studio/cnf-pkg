// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// fcode: colour schemes and the settings folder (a part of fcode.jex, imported in the order of the old file)

// ---------------------------------------------------------------- the colours of J2K
bool is_word(i64 c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_'; }
bool in_list(String list, String w) {
    String[] ws = list.split(" ");
    for i in 0..ws.len { if ws[i] == w { return true; } }
    return false;
}
// kinds: 0 text, 1 keyword, 2 text in quotes, 3 number, 4 comment, 5 type
i64[] kinds_of(String s) {
    load_words();
    i64[] k = arr(s.len + 1);
    for i in 0..s.len { k.push(0); }
    i64 i = 0;
    while i < s.len {
        i64 c = s[i] & 255;
        if c == '/' && i + 1 < s.len && s[i + 1] == '/' {
            for j in i..s.len { k[j] = 4; }
            return k;
        }
        if c == '/' && i + 1 < s.len && s[i + 1] == '*' {                     // a comment in /* */ (on one line)
            i64 j = i + 2;
            while j + 1 < s.len && !(s[j] == '*' && s[j + 1] == '/') { j += 1; }
            if j + 1 < s.len { j += 2; } else { j = s.len; }
            for q in i..j { k[q] = 4; }
            i = j;
            continue;
        }
        if c == '#' && i + 1 < s.len && is_word(s[i + 1] & 255) {              // #import #define #multithread
            i64 j = i + 1;
            while j < s.len && is_word(s[j] & 255) { j += 1; }
            for q in i..j { k[q] = 1; }
            i = j;
            continue;
        }
        if c == '"' || c == 39 {
            i64 j = i + 1;
            while j < s.len && (s[j] & 255) != c {
                if s[j] == '\\' { j += 1; }
                j += 1;
            }
            if j >= s.len { j = s.len - 1; }
            for q in i..j + 1 { k[q] = 2; }
            if c == '"' {                                                    // "... {value} ..." : the value is code
                i64 q = i + 1;
                while q < j {
                    if s[q] == '{' && q + 1 < j && s[q + 1] == '{' { q += 2; continue; }
                    if s[q] == '{' && q + 1 < j && (is_word(s[q + 1] & 255) || s[q + 1] == '(') {
                        i64 e = q + 1;
                        while e < j && s[e] != '}' { e += 1; }
                        if e < j { for z in q + 1..e { k[z] = 6; } }
                        q = e;
                    }
                    q += 1;
                }
            }
            i = j + 1;
        } else if c >= '0' && c <= '9' {
            i64 j = i;
            while j < s.len && (is_word(s[j] & 255) || s[j] == '.') { k[j] = 3; j += 1; }
            i = j;
        } else if is_word(c) {
            i64 j = i;
            while j < s.len && is_word(s[j] & 255) { j += 1; }
            String w = s.slice(i, j);
            i64 kind = 0;
            if in_list(g_kw_words, w) { kind = 1; }
            else if in_list(g_ty_words, w) { kind = 5; }
            else if c >= 'A' && c <= 'Z' && w.len > 1 { kind = 5; }              // Result, Map, your own structs and the modules (Fs::)
            else if in_list(g_fn_words, w) { kind = 7; }
            else if j < s.len && s[j] == '(' { kind = 7; }                           // the name of a function that is called or made
            if kind != 0 { for q in i..j { k[q] = kind; } }
            i = j;
        } else {
            i += 1;
        }
    }
    return k;
}
String rgb(i64 c) {
    return esc() + "[38;2;" + stg((c >> 16) & 255) + ";" + stg((c >> 8) & 255) + ";" + stg(c & 255) + "m";
}
String bgs() { return esc() + "[48;2;" + stg((c_bg >> 16) & 255) + ";" + stg((c_bg >> 8) & 255) + ";" + stg(c_bg & 255) + "m"; }
String color_of(i64 kind) {
    if kind == 1 { return rgb(c_kw); }
    if kind == 2 { return rgb(c_str); }
    if kind == 3 { return rgb(c_num); }
    if kind == 4 { return rgb(c_com); }
    if kind == 5 { return rgb(c_typ); }
    if kind == 6 { return rgb(c_num); }
    if kind == 7 { return rgb(c_fun); }
    return rgb(c_txt);
}
// the colours of a scheme: dark (the default), light, mono, amber; a file ~/.config/fcode/colors/NAME with lines  keyword = #RRGGBB  changes or adds one
void apply_scheme(String name) {
    scheme = name;
    c_kw = 0xFF7B72; c_fun = 0xD2A8FF; c_str = 0xA5D6FF; c_num = 0xFFA657; c_com = 0xA0AAB6; c_typ = 0x79C0FF; c_txt = 0xF5F5F5; c_gut = 0x8E99A6; c_sel = 0x44508A; c_bg = 0x0D1117;
    if name == "light" { c_fun = 0x8250DF; c_kw = 0xCF222E; c_str = 0x0A3069; c_num = 0x953800; c_com = 0x6E7781; c_typ = 0x0550AE; c_txt = 0x1F2328; c_gut = 0x8C959F; c_sel = 0xB6D6F2; c_bg = 0xFAFAFA; }
    else if name == "mono" { c_fun = 0xFFFFFF; c_kw = 0xFFFFFF; c_str = 0xCCCCCC; c_num = 0xCCCCCC; c_com = 0x808080; c_typ = 0xFFFFFF; c_txt = 0xE0E0E0; c_gut = 0x808080; c_sel = 0x444444; c_bg = 0x000000; }
    else if name == "amber" { c_fun = 0xFFE080; c_kw = 0xFFB000; c_str = 0xFFD060; c_num = 0xFFD060; c_com = 0x9A6B00; c_typ = 0xFFC030; c_txt = 0xFFB000; c_gut = 0x9A6B00; c_sel = 0x553A00; c_bg = 0x120C00; }
    if name == "devcpp" { c_fun = 0x000000; c_kw = 0x000080; c_str = 0x800080; c_num = 0xCC0000; c_com = 0x008000; c_typ = 0x000080; c_txt = 0x000000; c_gut = 0x808080; c_sel = 0xC0C0FF; c_bg = 0xFFFFFF; menubar = true; }
    String file = config_dir() + "/colors/" + name;
    Result<String, Error> r = Fs::read_text(file);
    if r.is_ok() {
        String[] ls = r.take().split("\n");
        for i in 0..ls.len {
            String[] kv = ls[i].split("=");
            if kv.len != 2 { continue; }
            String key = kv[0].trim();
            String val = kv[1].trim();
            if val.len != 7 || val[0] != '#' { continue; }
            i64 v = hex_value(val.slice(1, 7));
            if key == "keyword" { c_kw = v; } else if key == "string" { c_str = v; } else if key == "number" { c_num = v; } else if key == "function" { c_fun = v; }
            else if key == "comment" { c_com = v; } else if key == "type" { c_typ = v; } else if key == "text" { c_txt = v; }
            else if key == "background" { c_bg = v; } else if key == "gutter" { c_gut = v; } else if key == "selection" { c_sel = v; }
        }
    }
}
i64 hex_value(String h) {
    i64 v = 0;
    for i in 0..h.len {
        i64 c = h[i] & 255;
        i64 d = 0;
        if c >= '0' && c <= '9' { d = c - '0'; }
        else if c >= 'a' && c <= 'f' { d = c - 'a' + 10; }
        else if c >= 'A' && c <= 'F' { d = c - 'A' + 10; }
        v = v * 16 + d;
    }
    return v;
}
String config_dir() {
    Option<String> h = Env::get("HOME");
    String home = "";
    if h.is_some() { home = h.unwrap(); }
    String now = home + "/.config/fcode";
    String before = home + "/.config/coderin";                      // the folder of the old name is used when there is no new one
    if !Dir::exists(now) && Dir::exists(before) { return before; }
    return now;
}
