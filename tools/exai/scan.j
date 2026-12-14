// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// exai scan: looks for faces through the camera of the phone. It talks to the app with ESC ] 7777 ; camera ; ... BEL (the app of the
// terminal shows the camera): open, shot;PATH (the app answers camera-shot;PATH;BYTES), boxes;x,y,w,h;... (in thousandths), toast, close.


i64 read_byte(i64 wait_ms) {
    if !Input::ready(wait_ms) { return -1; }
    char b[2];
    i64 n = Sys::read(0, @b, 1);
    if n <= 0 { return -9; }
    return b[0] & 255;
}

// the next message of the app; "" when none came; "#quit" for Esc, q or Ctrl-C
String next_message(i64 wait_ms) {
    i64 c = read_byte(wait_ms);
    if c == -1 { return ""; }
    if c == -9 || c == 3 || c == 'q' { return "#quit"; }
    if c != 27 { return ""; }
    i64 d = read_byte(40);
    if d < 0 { return "#quit"; }
    if d != ']' { return ""; }
    String m = "";
    i64 e = read_byte(200);
    while e >= 0 && e != 7 && e != 27 && m.len < 4000 { m.push((char)e); e = read_byte(200); }
    if e == 27 { read_byte(40); }
    if m.starts_with("7777;") { return m.slice(5, m.len) + ""; }
    return "";
}

void camera_say(String what) { jout << "\e]7777;camera;" << what << "\a"; }

i64 thousandth(double v, double of) { i64 t = (i64)(v * 1000.0 / of); if t < 0 { t = 0; } if t > 1000 { t = 1000; } return t; }

// looks through the camera until the person leaves (once: until a face is seen); 0 when a face was seen
// model: the file of the model when the app does the work; "" when this program talks to the NPU itself (net, x, y)
i64 scan_camera(NpuNet^ net, float^ x, float^ y, String model, i64 side, double least, bool back, bool once, i64 seconds, String keep) {
    String folder = env_text("TMPDIR");
    if folder.len == 0 { folder = env_text("HOME"); }
    String shot = folder + "/exai-frame.jpg";
    String pictures = folder + "/";
    String which = "front";
    if back { which = "back"; }
    Term::raw_on();
    String open_it = "open;" + which + ";" + pictures + ";0.4;photo";
    jout << "opening the camera ...\r\n";
    camera_say(open_it);
    i64 began = Time::now_ms();
    bool ready = false;
    while !ready && Time::now_ms() - began < 30000 {
        String m = next_message(300);
        if m.starts_with("camera-ready") { ready = true; }
        else if m.starts_with("camera-error;") { Term::raw_off(); jerr << "exai: " << m.slice(13, m.len) << "\n"; return 1; }
        else if m == "#quit" || m == "camera-closed" {
            camera_say("close"); Term::raw_off();
            if m == "camera-closed" { jerr << "exai: the camera was closed before it was ready\n"; } else { jerr << "exai: stopped by a key before the camera was ready\n"; }
            return 1;
        }
    }
    if !ready { camera_say("close"); Term::raw_off(); jerr << "exai: the app did not answer: scan needs the camera of exshell (cnf app update)\n"; return 1; }
    i64 most = 0;
    i64 last = -1;
    bool waiting = false;
    i64 asked = 0;
    i64 next = Time::now_ms() + 600;
    i64 rc = 0;
    began = Time::now_ms();
    i64 looked = 0;                                              // pictures searched, pictures that could not be read, and the first one's size
    i64 unread = 0;
    String seen = "";
    String why_not = "";
    bool warned = false;
    i64 spent = 0;
    while true {
        i64 now = Time::now_ms();
        if seconds > 0 && now - began > seconds * 1000 { break; }
        if !warned && looked == 0 && now - began > 6000 { warned = true; String note = "toast;no picture to search yet (" + stg(unread) + " unreadable)"; camera_say(note); }
        if waiting && now - asked > 8000 { waiting = false; }
        if !waiting && now >= next { String ask = "shot;" + shot; camera_say(ask); waiting = true; asked = now; }
        String m = next_message(60);
        if m.len == 0 { continue; }
        if m == "#quit" || m == "camera-closed" { break; }
        if m.starts_with("camera-error;") { jerr << "exai: " << m.slice(13, m.len) << "\n"; rc = 1; break; }
        if m == "camera-busy" { waiting = false; next = Time::now_ms() + 500; continue; }
        String mine = "camera-shot;" + shot + ";";
        if !m.starts_with(mine) { continue; }
        waiting = false;
        next = Time::now_ms() + 100;
        i64 t0 = Time::now_ms();
        Result<String, Error> rd = Fs::read_bytes(shot);
        if rd.is_err() { unread += 1; why_not = "the file cannot be read"; continue; }
        String data = rd.take();
        Face[] faces = arr(16);
        i64 pw = 0;
        i64 ph = 0;
        if model.len > 0 {                                       // in the app: it reads the picture and runs the NPU
            String no = faces_by_app(shot, model, side, least, faces, @pw, @ph);
            if no.len > 0 {
                unread += 1; why_not = no + "";
                if unread >= 3 { jerr << "exai: " << no << "\r\n"; rc = 1; break; }
                continue;
            }
        } else {
            bool fine = false;
            Image im = Jpeg::decode(data, @fine);
            if !fine { unread += 1; why_not = Jpeg::error() + ""; continue; }
            i64 turn = exif_turn(data);
            double scale = picture_input(im, turn, side, x);
            if !net[0].run(x, y) { jerr << "exai: the NPU could not run the model\r\n"; rc = 1; break; }
            Face[] got = best_faces(faces_of(net, y, side, least));
            for k in 0..got.len { Face f = in_dots(got[k], scale); faces.push(f); }
            pw = im.w; ph = im.h;
            if turn == 6 || turn == 8 { pw = im.h; ph = im.w; }
        }
        if looked == 0 { seen = stg(pw) + "x" + stg(ph); }
        looked += 1;
        spent += Time::now_ms() - t0;
        double wide = (double)pw;
        double high = (double)ph;
        String boxes = "boxes";
        i64 sure = 0;
        for k in 0..faces.len {
            Face f = faces[k];
            boxes = boxes + ";" + stg(thousandth(f.x, wide)) + "," + stg(thousandth(f.y, high)) + "," + stg(thousandth(f.w, wide)) + "," + stg(thousandth(f.h, high));
            if percent(f.score) > sure { sure = percent(f.score); }
        }
        camera_say(boxes);
        if faces.len != last {
            last = faces.len;
            String noun = " faces";
            if faces.len == 1 { noun = " face"; }
            String line = stg(faces.len) + noun;
            if faces.len > 0 { line = line + "  " + stg(sure) + "%"; }
            String note = "toast;" + line;
            camera_say(note);
            jout << line << "\r\n";
        }
        if faces.len > most { most = faces.len; }
        if once && faces.len > 0 {
            if keep.len > 0 { if Fs::write_text(keep, data).is_ok() { jout << "kept in " << keep << "\r\n"; } else { jerr << "exai: cannot write " << keep << "\r\n"; rc = 1; } }
            break;
        }
    }
    camera_say("close");
    Fs::remove(shot);
    Term::raw_off();
    jout << "pictures searched: " << looked;
    if looked > 0 { i64 each = spent / looked; jout << " (" << seen << ", " << each << " ms each)"; }
    jout << "\n";
    if unread > 0 { jout << "unreadable: " << unread << " (" << why_not << ")\n"; }
    if rc != 0 { return rc; }
    jout << "most faces seen: " << most << "\n";
    if most > 0 { return 0; }
    return 1;
}
