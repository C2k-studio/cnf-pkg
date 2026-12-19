// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// live.j: `airc scan wifi` and `airc scan lan` (owner, 2026-12-15): a radar that looks for signals until a key is pressed (q, Esc or Ctrl-C).
//   wifi: the WiFi networks and hotspots around: the app cmf scans (its command `wifi`), or on a Linux machine `nmcli`; a dot for each network on the radar (the nearer to the middle the
//         stronger), green = new, red = open (no password), yellow = weak, white = the others; the strongest are listed under the radar.
//   lan:  the devices of this network (the same /24 as this machine): every host is tried on a few ports (an answer or a refusal means the host is there); a dot for each device.
// Only on a terminal; without one the first look is written as a plain list and the command ends. Library animsfx: a sound when something new is found.
#import <animsfx>
#import <menu>

// ---- keys (a key within ms milliseconds; -1 none)
i64 live_key(i64 ms) {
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

// a key, with the arrows as 1000 (up) and 1001 (down); a lone Esc is 27
i64 live_key2(i64 ms) {
    i64 k = live_key(ms);
    if k != 27 { return k; }
    i64 k2 = live_key(40);
    if k2 < 0 { return 27; }
    if k2 != '[' && k2 != 'O' { return 27; }
    i64 k3 = live_key(40);
    if k3 == 'A' { return 1000; }
    if k3 == 'B' { return 1001; }
    return 0 - 1;
}

String live_ascii() { return " !\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{|}~"; }

// reads a password in the raw terminal (shown as dots); Enter ends it, Esc leaves it ("" and cancelled = true)
String live_password(String name, bool[] cancelled) {
    jout << "\r\x1b[K  password for " << name << ": ";
    String pw = "";
    while true {
        i64 k = live_key(200);
        if k == 13 || k == 10 { break; }
        if k == 27 || k == 3 { cancelled.push(true); jout << "\r\x1b[K"; return ""; }
        if k == 127 || k == 8 { if pw.len > 0 { pw = pw.slice(0, pw.len - 1) + ""; jout << "\x08 \x08"; } }
        else if k >= 32 && k < 127 { pw = pw + live_ascii().slice(k - 32, k - 31); jout << "•"; }
    }
    jout << "\r\x1b[K";
    return pw;
}

bool live_leave(i64 k) { return k == 'q' || k == 'Q' || k == 27 || k == 3 || k == 0 - 2; }

// a sound that does not make the picture wait: the app answers one request at a time, and a Bluetooth scan keeps it busy for about 4 s, so the sound is asked by a short process of its own
void live_sound(String name) {
    i64 pid = Sys::fork();
    if pid != 0 { return; }
    Sfx::play(name);
    Sys::exit(0);
}

// a frame over the last one (no clearing between frames: no blink); lines = how many lines it has
i64 g_live_lines;
i64 g_live_tick_at;                 // the turn of the sweep (plus 1; 0 = none yet) that last played radar_tick
// takes the picture off the screen (before a menu or a question is written under the cursor)
void live_erase() {
    if g_live_lines > 0 { jout << Anim::glow_on() << "\x1b[" << stg(g_live_lines) << "A\x1b[J"; g_live_lines = 0; }
}
void live_put(String text, i64 lines) {
    if g_live_lines > 0 { jout << "\x1b[" << stg(g_live_lines) << "A"; }
    jout << Anim::glow_off() << text.replace("\n", "\x1b[K\n");
    if g_live_lines > lines { jout << "\x1b[J"; }
    g_live_lines = lines;
    i64 turn = Time::now_ms() / Anim::turn_ms() + 1;
    if turn != g_live_tick_at { g_live_tick_at = turn; if Ex::inside() { live_sound("radar_tick"); } }
}

i64 live_cols() {
    i64 c = Term::cols();
    if c < 20 { c = 70; }
    return c;
}

// ---------------------------------------------------------------- WiFi
// the networks as lines  SSID|BSSID|dBm|MHz|capabilities  (from the app, or from nmcli); "" with a reason in why
String wifi_read(String[] why) { return signal_read(why, false); }

String signal_read(String[] why, bool bluetooth) {
    if bluetooth {
        if !Ex::inside() { why.push("the Bluetooth scan needs the app cmf (it has the Bluetooth of the phone)"); return ""; }
        ExResult br = Ex::ask1("bluetooth");
        if !br.ok { why.push(br.text + ""); return ""; }
        String shaped = "";
        String[] bl = br.text.split("\n");
        for i in 0..bl.len { String[] f = bl[i].split("|"); if f.len >= 4 { shaped = shaped + f[0] + "|" + f[1] + "|" + f[2] + "|0|" + f[3] + "\n"; } }
        return shaped;
    }
    if Ex::inside() {
        ExResult r = Ex::ask1("wifi");
        if !r.ok { why.push(r.text + ""); return ""; }
        return r.text + "";
    }
    String[] a = arr(8);
    a.push("-t"); a.push("-f"); a.push("SSID,BSSID,SIGNAL,FREQ,SECURITY"); a.push("dev"); a.push("wifi"); a.push("list");
    Result<String, Error> r = Proc::output("nmcli", a);
    if !r.is_ok() { why.push("this needs the app cmf (it scans the WiFi) or nmcli on Linux"); return ""; }
    String out = "";
    String[] ls = r.take().split("\n");
    for i in 0..ls.len {
        String l = ls[i].replace("\\:", "~") + "";                          // the colons inside a BSSID are escaped by nmcli
        String[] f = l.split(":");
        if f.len < 5 { continue; }
        i64 pct = whole_of(f[2] + "", 0);
        i64 dbm = pct / 2 - 100;                                              // the percent of nmcli, as dBm (0..100 % = -100..-50 dBm)
        out = out + f[0] + "|" + (f[1] + "").replace("~", ":") + "|" + stg(dbm) + "|" + (f[3] + "").replace(" MHz", "") + "|" + f[4] + "\n";
    }
    return out;
}

// how weak a network is: the dBm without its minus sign (50 is strong, 95 is very weak); 99 when it cannot be read
i64 wifi_weak(String line) {
    String[] f = line.split("|");
    if f.len < 3 { return 99; }
    String d = (f[2] + "").replace("-", "");
    return whole_of(d + "", 99);
}

i64 wifi_channel(i64 mhz) {
    if mhz >= 2400 && mhz < 3000 { return (mhz - 2407) / 5; }
    if mhz >= 5000 { return (mhz - 5000) / 5; }
    return 0;
}

String wifi_security(String caps) {
    if caps.contains("WPA3") || caps.contains("SAE") { return "WPA3"; }
    if caps.contains("WPA2") { return "WPA2"; }
    if caps.contains("WPA") { return "WPA"; }
    if caps.contains("WEP") { return "WEP"; }
    return "open";
}

String live_pad(String s, i64 n) {
    String r = s;
    while Anim::letters(r) < n { r = r + " "; }
    return Anim::fit(r, n);
}


// ---------------------------------------------------------------- Bluetooth in the background
// A Bluetooth scan of the app takes about 4 seconds, and asking for it in the loop of the radar froze the keys and the picture (owner: "scan bt hangs").
// So a helper process asks again and again and writes each answer to a file (the new answer replaces the old one in one step); the loop only reads the file.
String bt_file_path() {
    String tmp = Env::get("TMPDIR").or("/tmp");
    return tmp + "/airc-bt-" + stg(Sys::getpid()) + ".txt";
}

// starts the helper; its process number (0 when it could not start)
i64 bt_helper_start(String path) {
    i64 pid = Sys::fork();
    if pid < 0 { return 0; }
    if pid == 0 {
        String part = path + ".new";
        while true {
            String[] w = arr(1);
            String got = signal_read(w, true);
            if got.len > 0 || w.len == 0 {
                Fs::write_text(part, got);
                Sys::rename(part.c(), path.c());
            }
            Time::sleep_ms(600);
        }
    }
    return pid;
}

// the last answer of the helper ("" when it has none yet)
String bt_file_read(String path) {
    Result<String, Error> r = Fs::read_text(path);
    switch r {
        Result::Ok(t): { return t; }
        Result::Err(e): { return ""; }
    }
    return "";
}

void bt_helper_stop(i64 pid, String path) {
    if pid > 0 { Sys::kill(pid, 9); }
    Sys::unlink(path.c());
    String part = path + ".new";
    Sys::unlink(part.c());
}


// ---------------------------------------------------------------- the direction of a network (owner 2026-12-15: "the dots go on the radar by the direction of the signal")
// A WiFi scan tells how strong a signal is, not where it comes from. With the compass of the phone (the command `heading` of the app) the radar keeps, for each network, the direction in which the
// phone pointed when its signal was strongest: turn slowly, and the dot moves to the way of the router. (A body in front of the antenna weakens the signal: a rough way, not an exact one.)
// The list is  bssid=weak@degrees|  (weak: the dBm without its minus sign, so the smaller is the stronger; degrees from the north).
String g_bearing;
bool g_compass;                       // true when a direction was read (the status says what to do)
bool g_no_compass;                    // true when the phone has none: not asked again

// the direction of the phone in degrees, -1 when there is none
i64 heading_now() {
    if g_no_compass || !Ex::inside() { return 0 - 1; }
    ExResult hr = Ex::ask1("heading");
    if !hr.ok { g_no_compass = true; return 0 - 1; }
    i64 v = whole_of(hr.text + "", 0 - 1);
    if v >= 0 { g_compass = true; }
    return v;
}

// what is kept for a network: "weak@degrees", "" when nothing
String bearing_get(String bssid) {
    String[] es = g_bearing.split("|");
    for i in 0..es.len {
        String e = es[i] + "";
        String key = bssid + "=";
        if e.starts_with(key) { return e.slice(key.len, e.len) + ""; }
    }
    return "";
}

// keeps the direction of this look when the signal is as strong as the best one so far (or the network is new)
void bearing_put(String bssid, i64 weak, i64 deg) {
    String[] es = g_bearing.split("|");
    String key = bssid + "=";
    String out = "";
    bool found = false;
    for i in 0..es.len {
        String e = es[i] + "";
        if e.len == 0 { continue; }
        if e.starts_with(key) {
            found = true;
            String[] p = (e.slice(key.len, e.len) + "").split("@");
            i64 old = whole_of(p[0] + "", 999);
            if weak <= old { e = key + stg(weak) + "@" + stg(deg); }
        }
        out = out + e + "|";
    }
    if !found { out = out + key + stg(weak) + "@" + stg(deg) + "|"; }
    g_bearing = out;
}

// a new look at the networks: the direction of the phone now goes with every network that was seen
void bearing_note(String data) {
    i64 hd = heading_now();
    if hd < 0 { return; }
    String[] ls = data.split("\n");
    for i in 0..ls.len {
        String[] f = ls[i].split("|");
        if f.len < 5 { continue; }
        bearing_put(f[1] + "", wifi_weak(ls[i] + ""), hd);
    }
}

i64 cmd_scan_wifi(String[] a) { return cmd_scan_signals(a, false); }
i64 cmd_scan_bluetooth(String[] a) { return cmd_scan_signals(a, true); }

// the radar of the signals around: WiFi networks or Bluetooth devices (until q). The first nine are drawn on the radar as their number (1..9) and listed with their names; the arrows
// choose one (the mark ▶); in the WiFi radar j joins the chosen network (the app asks Android; a secured network asks for its password here first).
i64 cmd_scan_signals(String[] a, bool bt) {
    String what = "WiFi";
    String noun = "networks";
    if bt { what = "Bluetooth"; noun = "devices"; }
    bool terminal = Sys::isatty(1) == 0;
    String[] why = arr(2);
    String data = "";
    if bt && terminal {                                                  // Bluetooth on a screen: the radar starts at once and the helper brings the devices
        if !Ex::inside() { jerr << "airc: the Bluetooth scan needs the app cmf (it has the Bluetooth of the phone)\n"; return 1; }
    } else {
        data = signal_read(why, bt);
        if data.len == 0 && why.len > 0 { jerr << "airc: " << why[0] << "\n"; return 1; }
    }
    if !terminal {                                                       // a pipe: one plain list and the end
        String[] ls = data.split("\n");
        for i in 0..ls.len { String[] f = ls[i].split("|"); if f.len >= 5 { jout << f[0] << "  " << f[2] << " dBm  channel " << wifi_channel(whole_of(f[3] + "", 0)) << "  " << wifi_security(f[4] + "") << "\n"; } }
        return 0;
    }
    if !Term::raw_on() { jerr << "airc: no terminal to read keys from\n"; return 1; }
    jout << "\x1b[?25l";
    String btpath = "";
    i64 btpid = 0;
    if bt { btpath = bt_file_path(); btpid = bt_helper_start(btpath); }
    g_bearing = "";
    if !bt { bearing_note(data); }
    String seen = "|";                                                   // the addresses that were seen, to say what is new
    i64 t0 = Time::now_ms();
    i64 last_read = t0;
    i64 sound_at = 0;
    i64 total_seen = 0;
    i64 sel = 0;
    String note = "";
    i64 note_at = 0;
    bool done = false;
    String summary = "";
    while !done {
        i64 now = Time::now_ms();
        if bt {
            if now - last_read > 500 { String fresh_bt = bt_file_read(btpath); if fresh_bt.len > 0 { data = fresh_bt; } last_read = now; }
        } else if now - last_read > 3000 { data = signal_read(why, bt); last_read = now; bearing_note(data); }
        String[] ls = data.split("\n");
        // sort by signal (strongest first)
        String[] nets = arr(ls.len + 1);
        for i in 0..ls.len { if ls[i].len > 5 { nets.push(ls[i] + ""); } }
        for i in 1..nets.len {
            String x = nets[i] + "";
            i64 xs = wifi_weak(x);
            i64 j = i - 1;
            while j >= 0 {
                String nj = nets[j] + "";
                if wifi_weak(nj) <= xs { break; }
                nets[j + 1] = nets[j];
                j -= 1;
            }
            nets[j + 1] = x;
        }
        if sel >= nets.len { sel = nets.len - 1; }
        if sel < 0 { sel = 0; }
        String blips = "";
        String log = "";
        bool anew = false;
        i64 first = sel - 5;
        if first < 0 { first = 0; }
        for i in 0..nets.len {
            String[] f = nets[i].split("|");
            String key = "|" + f[1] + "|";
            bool fresh = !seen.contains(key);
            if fresh { seen = seen + f[1] + "|"; total_seen += 1; anew = true; }
            String sec = wifi_security(f[4] + "");
            if bt { sec = f[4] + ""; }
            i64 dbm = 0 - whole_of((f[2] + "").replace("-", ""), 80);
            String cw = "w";
            if sec == "open" { cw = "r"; } else if dbm < 0 - 80 { cw = "y"; }
            String devname = f[0] + "";
            if bt && devname == "(no name)" { cw = "r"; }                    // a device that gives no name
            if fresh { cw = "g"; }
            i64 ring = 2 + (0 - dbm - 30) / 7;
            if ring < 2 { ring = 2; } if ring > 9 { ring = 9; }
            i64 ang = whole_of(f[1].replace(":", "").slice(0, 3) + "", 0) % 360;
            String kept_dir = bearing_get(f[1] + "");
            if kept_dir.len > 0 { String[] kd = kept_dir.split("@"); if kd.len == 2 { ang = whole_of(kd[1] + "", ang); } }       // where the phone pointed when the signal was strongest
            i64 dx = ring * Anim::sin1000(ang) / 1000;
            i64 dy = 0 - ring * 5 / 10 * Anim::cos1000(ang) / 1000;
            if blips.len > 0 { blips = blips + ";"; }
            blips = blips + stg(dx) + " " + stg(dy) + " " + cw;
            if i < 9 { blips = blips + " " + stg(i + 1); }                    // the number of the network on the radar
            if i >= first && i < first + 6 {
                String mark = "  ";
                if i == sel { mark = "> "; }
                String num = " ";
                if i < 9 { num = stg(i + 1); }
                String name = live_pad(f[0] + "", 14);
                if bt { log = log + mark + num + " " + name + " " + stg(dbm) + " dBm  " + sec + "\n"; }
                else { log = log + mark + num + " " + name + " " + stg(dbm) + " dBm  ch" + stg(wifi_channel(whole_of(f[3] + "", 0))) + " " + sec + "\n"; }
            }
        }
        if anew && now - sound_at > 1500 { sound_at = now; live_sound("target_acquired"); }
        if log.len > 0 { log = log.slice(0, log.len - 1) + ""; }
        String keys = "q leaves";
        if bt { keys = "arrows choose, p pairs, u unpairs, q leaves"; }
        if !bt { keys = "arrows choose, j joins, q leaves"; if g_compass { keys = "turn slowly: dots go to the signal, j joins, q leaves"; } }
        String status = what + ": " + stg(nets.len) + " " + noun + "   (" + keys + ")";
        if note.len > 0 && now - note_at < 8000 { status = note; }
        String pic = Anim::scanup_fit(now - t0, 23, 11, blips, status, 0, 0, log, live_cols());
        live_put(pic, Anim::scanup_lines(11, log));
        i64 k = live_key2(120);
        if live_leave(k) { done = true; }
        else if k == 1000 { if sel > 0 { sel -= 1; } }                                             // the arrows choose a line (the mark >)
        else if k == 1001 { if sel + 1 < nets.len { sel += 1; } }
        else if bt && (k == 'p' || k == 'P' || k == 'u' || k == 'U') && nets.len > 0 {          // p pairs with the chosen device, u unpairs it (the app asks Android)
            String[] bf = nets[sel].split("|");
            String verb = "btpair";
            if k == 'u' || k == 'U' { verb = "btunpair"; }
            String[] bw = arr(2);
            bw.push(verb); bw.push(bf[1] + "");
            ExResult bres = Ex::request(bw);
            String shown_name = bf[0] + "";
            note = shown_name + ": " + bres.text;
            note_at = Time::now_ms();
        }
        else if (k == 'j' || k == 'J') && nets.len > 0 {
            if bt { note = "p pairs with the chosen device, u unpairs it (arrows choose)"; note_at = Time::now_ms(); }
            else {
                // a box to move through the names and choose one (the library menu): the arrows move, Enter joins, Esc gives it up
                live_erase();
                String items = "";
                for q in 0..nets.len {
                    String[] pf = nets[q].split("|");
                    i64 pd = 0 - whole_of((pf[2] + "").replace("-", ""), 80);
                    if q > 0 { items = items + "\n"; }
                    items = items + pf[0] + "\t" + stg(pd) + " dBm  ch" + stg(wifi_channel(whole_of(pf[3] + "", 0))) + "  " + wifi_security(pf[4] + "");
                }
                i64 pick = Menu::choose("Join which WiFi?", items);
                Term::raw_on();                                         // the menu left the raw mode: back to it
                jout << "\x1b[?25l";
                if pick < 0 { note = "joining was given up"; note_at = Time::now_ms(); }
                else {
                    String[] f = nets[pick].split("|");
                    String nm = f[0] + "";
                    String sec = wifi_security(f[4] + "");
                    String pw = "";
                    bool[] cancelled = arr(1);
                    if sec != "open" { pw = live_password(nm, cancelled); }
                    if cancelled.len == 0 {
                        String[] w = arr(4);
                        w.push("wifijoin"); w.push(nm); w.push(pw); w.push(sec);
                        ExResult jr = Ex::request(w);
                        note = "join " + nm + ": " + jr.text;
                        if !jr.ok { note = "join " + nm + " failed: " + jr.text; }
                    } else { note = "joining " + nm + " was given up"; }
                    note_at = Time::now_ms();
                }
            }
        }
        summary = data;
    }
    Term::raw_off();
    if bt { bt_helper_stop(btpid, btpath); }
    jout << "\x1b[?25h";
    g_live_lines = 0;
    Sfx::play("radar_ping");
    jout << "\n";
    String[] fl = summary.split("\n");
    i64 n = 0;
    for i in 0..fl.len {
        String[] f = fl[i].split("|");
        if f.len < 5 { continue; }
        n += 1;
        if bt { jout << live_pad(f[0] + "", 20) << " " << f[2] << " dBm  " << f[4] << "  " << f[1] << "\n"; }
        else { jout << live_pad(f[0] + "", 20) << " " << f[2] << " dBm  channel " << wifi_channel(whole_of(f[3] + "", 0)) << "  " << wifi_security(f[4] + "") << "  " << f[1] << "\n"; }
    }
    jout << stg(n) << " " << noun << " (the last look)\n";
    return 0;
}

// ---------------------------------------------------------------- LAN
// this machine's address on the network (a UDP socket "connected" to a far address sends nothing; it only picks the way): "" when there is none
String lan_my_ip() {
    i64 fd = Sys::socket_udp();
    if fd < 0 { return ""; }
    char sa[16];
    Net::make_addr(@sa, 8, 8, 8, 8, 53);
    if Sys::connect(fd, @sa, 16) < 0 { Sys::close(fd); return ""; }
    char me[16];
    i64 len = 16;
    for k in 0..16 { me[k] = 0; }
    if Sys::getsockname(fd, @me, @len) < 0 { Sys::close(fd); return ""; }
    Sys::close(fd);
    return stg(me[4] & 255) + "." + stg(me[5] & 255) + "." + stg(me[6] & 255) + "." + stg(me[7] & 255);
}

// try the hosts base.from .. base.to-1 at the same time: an open port or a refusal means that the host is there (alive[host] = 1)
void lan_batch(i64 b0, i64 b1, i64 b2, i64 from, i64 to, i64 ms, i64[] alive) {
    i64[] ports = arr(4);
    ports.push(80); ports.push(443); ports.push(22); ports.push(445);
    i64 n = (to - from) * ports.len;
    i64^ pf = (i64^)Mem::alloc(8 * (n + 1));
    i64 pending = 0;
    i64[] owner = arr(n + 1);
    for k in 0..n { owner.push(0); pf[k] = 4294967295; }
    i64 at = 0;
    for h in from..to {
        for p in 0..ports.len {
            i64 fd = Sys::socket_tcp();
            owner[at] = h;
            if fd >= 0 {
                Sys::nonblock(fd);
                char sa[16];
                Net::make_addr(@sa, b0, b1, b2, h, ports[p]);
                i64 r = Sys::connect(fd, @sa, 16);
                if r == 0 { alive[h] = 1; Sys::close(fd); }
                else if r == 0 - 115 { pf[at] = fd | (4 << 32); pending += 1; }
                else { Sys::close(fd); }
            }
            at += 1;
        }
    }
    i64 started = Time::now_ms();
    while pending > 0 {
        i64 left = ms - (Time::now_ms() - started);
        if left <= 0 { break; }
        char ts[16];
        i64^ t = (i64^)@ts;
        t[0] = left / 1000;
        t[1] = (left % 1000) * 1000000;
        i64 r = Sys::ppoll(pf, n, @ts);
        if r <= 0 { break; }
        for i in 0..n {
            i64 fd = pf[i] & 4294967295;
            if fd == 4294967295 { continue; }
            i64 rev = (pf[i] >> 48) & 65535;
            if rev == 0 { continue; }
            char eb[8];
            i64 len = 4;
            for k in 0..8 { eb[k] = 0; }
            Sys::getsockopt(fd, 1, 4, @eb, @len);
            i64 e = (eb[0] & 255) | ((eb[1] & 255) << 8);
            if e == 0 || e == 111 { alive[owner[i]] = 1; }                   // connected, or refused: the host is there
            Sys::close(fd);
            pf[i] = 4294967295;
            pending -= 1;
        }
    }
    for i in 0..n { i64 fd = pf[i] & 4294967295; if fd != 4294967295 { Sys::close(fd); } }
}

i64 cmd_scan_lan(String[] a) {
    String me = lan_my_ip();
    if me.len == 0 { jerr << "airc: this machine has no network (no address found)\n"; return 1; }
    i64[] mo = octets_of(me);
    bool terminal = Sys::isatty(1) == 0;
    i64[] alive = arr(256);
    for k in 0..256 { alive.push(0); }
    i64[] found_at = arr(256);
    for k in 0..256 { found_at.push(0); }
    if !terminal {                                                       // a pipe: one sweep, a plain list
        for h in 1..255 { if h % 32 == 1 { i64 to = h + 32; if to > 255 { to = 255; } lan_batch(mo[0], mo[1], mo[2], h, to, 350, alive); } }
        for h in 1..255 { if alive[h] == 1 { jout << mo[0] << "." << mo[1] << "." << mo[2] << "." << h << "\n"; } }
        return 0;
    }
    if !Term::raw_on() { jerr << "airc: no terminal to read keys from\n"; return 1; }
    jout << "\x1b[?25l";
    i64 t0 = Time::now_ms();
    i64 at = 1;
    i64 sweeps = 0;
    i64 sound_at = 0;
    bool done = false;
    String net = stg(mo[0]) + "." + stg(mo[1]) + "." + stg(mo[2]) + ".";
    while !done {
        i64 now = Time::now_ms();
        i64 to = at + 32;
        if to > 255 { to = 255; }
        i64[] before = arr(256);
        for k in 0..256 { before.push(alive[k]); }
        lan_batch(mo[0], mo[1], mo[2], at, to, 400, alive);
        bool anew = false;
        for h in at..to { if alive[h] == 1 && before[h] == 0 { anew = true; found_at[h] = Time::now_ms(); } }
        at = to;
        if at >= 255 { at = 1; sweeps += 1; }
        String blips = "";
        String log = "";
        i64 count = 0;
        for h in 1..255 {
            if alive[h] == 0 { continue; }
            count += 1;
            String cw = "w";
            if Time::now_ms() - found_at[h] < 6000 && found_at[h] > 0 { cw = "g"; }
            if h == mo[3] { cw = "y"; }
            if blips.len > 0 { blips = blips + ";"; }
            blips = blips + Anim::dot(net + stg(h), cw);
        }
        i64 listed = 0;
        for h in 1..255 { if alive[h] == 1 && listed < 6 { String tag = ""; if h == mo[3] { tag = "  (this machine)"; } log = log + net + stg(h) + tag + "\n"; listed += 1; } }
        if log.len > 0 { log = log.slice(0, log.len - 1) + ""; }
        if anew && now - sound_at > 1500 { sound_at = now; live_sound("target_acquired"); }
        String status = "LAN " + net + "x: " + stg(count) + " devices, looking at ." + stg(at) + "  (q leaves)";
        live_put(Anim::scanup_fit(now - t0, 23, 11, blips, status, at, 254, log, live_cols()), Anim::scanup_lines(11, log));
        i64 k = live_key(10);
        if live_leave(k) { done = true; }
    }
    Term::raw_off();
    jout << Anim::glow_on() << "\x1b[?25h";
    g_live_lines = 0;
    Sfx::play("radar_ping");
    jout << "\n";
    i64 n = 0;
    for h in 1..255 { if alive[h] == 1 { n += 1; String tag = ""; if h == mo[3] { tag = "  (this machine)"; } jout << net << h << tag << "\n"; } }
    jout << stg(n) << " devices on " << net << "0/24\n";
    return 0;
}
