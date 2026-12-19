// airc wifi on|off and airc bt on|off: switch the radios (owner, 2026-12-19).
// In the app cmf: its commands `wifiset` / `btset`. Android 10 and newer do not let an app switch the WiFi (the system opens its own panel, a window where the person switches it),
// and from Android 13 the same for Bluetooth: the answer of the app says which happened. On Linux: nmcli (WiFi) and bluetoothctl (Bluetooth).
i64 cmd_power(String[] a, bool wifi) {
    String word = "bt";
    String verb = "btset";
    if wifi { word = "wifi"; verb = "wifiset"; }
    if a.len != 2 || (a[1] != "on" && a[1] != "off") { jerr << "airc " << word << " on|off   (switch the " << word << " on or off)\n"; return 2; }
    String state = a[1] + "";
    if Ex::inside() {
        String[] w = arr(2);
        w.push(verb); w.push(state);
        ExResult r = Ex::request(w);
        if r.ok { jout << r.text << "\n"; return 0; }
        jerr << "airc " << word << ": " << r.text << "\n";
        return 1;
    }
    String[] args = arr(4);
    String prog = "nmcli";
    if wifi { args.push("radio"); args.push("wifi"); args.push(state); }
    else { prog = "bluetoothctl"; args.push("power"); args.push(state); }
    switch Proc::run(prog, args) {
        Result::Ok(code): { if code == 0 { return 0; } if code != 127 { return code; } }
        Result::Err(e): { }
    }
    jerr << "airc " << word << ": needs the app cmf, or " << prog << " on this machine\n";
    return 1;
}
