// player.j -- a song in a window of cmf: its name, the time, a bar that shows where it is (touch it to go there), and buttons for
// pause / play, stop and 10 seconds back or forward. The song is played by the app (the words audio;play audio;pause audio;seek ...); the window is
// a PopupCanvas (the screen window of the app drawn by this program). Keys: space pause or play, Left / Right 10 seconds, q or Esc end.
#import <popupcanvas>

#define PL_W 480
#define PL_H 180
#define PL_BAR_X 24
#define PL_BAR_W 432
#define PL_BAR_Y 70
#define PL_BTN_Y 112
#define PL_BTN_H 46

String pl_clock(i64 ms) {
    i64 s = ms / 1000;
    i64 m = s / 60;
    i64 r = s % 60;
    String t = stg(m) + ":";
    if r < 10 { t = t + "0"; }
    return t + stg(r);
}

// the letters of the 3 x 5 font: capitals, digits and a few signs; other letters become a ?
String pl_text_of(String name) {
    String o = "";
    String up = name.upper();
    for i in 0..up.len {
        i64 c = up[i];
        bool ok = (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == ' ' || c == '.' || c == '-' || c == '_' || c == ':';
        if ok { o.push((char)c); } else { o.push('?'); }
    }
    if o.len > 38 { o = o.slice(0, 35) + "..."; }
    return o;
}

// the buttons: the number of the one at (x, y), or -1: 0 back 10 s, 1 pause / play, 2 stop, 3 forward 10 s
i64 pl_button_at(i64 x, i64 y) {
    if y < PL_BTN_Y || y > PL_BTN_Y + PL_BTN_H { return 0 - 1; }
    for b in 0..4 {
        i64 left = 36 + b * 108;
        if x >= left && x <= left + 96 { return b; }
    }
    return 0 - 1;
}

void pl_button(Canvas2d^ c, i64 b, String label, bool lit) {
    i64 left = 36 + b * 108;
    i64 face = Color::rgb(46, 58, 82);
    if lit { face = Color::rgb(60, 130, 90); }
    c^.rect((double)left, (double)PL_BTN_Y, 96.0, (double)PL_BTN_H, face);
    double w = (double)label.len * 4.0 * 3.0;
    canvas_text(c, (double)left + (96.0 - w) / 2.0 + 1.0, (double)PL_BTN_Y + 15.0, label, 3.0, Color::rgb(240, 244, 255));
}

void pl_draw(PopupCanvas^ win, String title, i64 pos, i64 len, i64 state) {
    Canvas2d^ c = @win^.sc;
    c^.clear(Color::rgb(16, 22, 38));
    canvas_text(c, 24.0, 18.0, title, 3.0, Color::rgb(250, 230, 150));
    // the bar: the track, and the part that was played
    c^.rect((double)PL_BAR_X, (double)PL_BAR_Y, (double)PL_BAR_W, 12.0, Color::rgb(52, 62, 86));
    i64 done = 0;
    if len > 0 { done = pos * PL_BAR_W / len; }
    if done > PL_BAR_W { done = PL_BAR_W; }
    c^.rect((double)PL_BAR_X, (double)PL_BAR_Y, (double)done, 12.0, Color::rgb(90, 190, 130));
    c^.rect((double)(PL_BAR_X + done - 3), (double)(PL_BAR_Y - 4), 6.0, 20.0, Color::rgb(255, 255, 255));
    canvas_text(c, 24.0, 90.0, pl_clock(pos), 2.0, Color::rgb(200, 210, 230));
    String total = pl_clock(len);
    canvas_text(c, (double)(PL_BAR_X + PL_BAR_W) - (double)total.len * 8.0, 90.0, total, 2.0, Color::rgb(200, 210, 230));
    pl_button(c, 0, "-10", false);
    String pp = "PAUSE";
    if state == 2 { pp = "PLAY"; }
    pl_button(c, 1, pp, state == 2);
    pl_button(c, 2, "STOP", false);
    pl_button(c, 3, "+10", false);
}

void pl_say(String what) { jout << "\e]7777;audio;" << what << "\a"; __flush(); }

// the player: 0 when the song ended or the person stopped it
i64 play_window(String path, String shown_name) {
    if !PopupCanvas::available() { jerr << "afengine: a song window needs the terminal of cmf\n"; return 1; }
    PopupCanvas win = PopupCanvas::open(PL_W, PL_H);
    if !win.ok { jerr << "afengine: " << win.why << "\n"; return 1; }
    String title = pl_text_of(shown_name);
    pl_say("play;" + path);
    i64 pos = 0; i64 len = 0; i64 state = 1;
    i64 started = Time::now_ms();
    i64 last_ask = 0;
    i64 last_seek = 0;
    bool seen = false;                                  // a reply of the app was seen: the song is known
    bool dragging = false;
    bool failed = false;
    bool stopped = false;                               // STOP was touched: the song is silent and at the start, the window stays (the cross closes it)
    pl_draw(@win, title, pos, len, state);
    win.present();
    while win.alive {
        i64 now = Time::now_ms();
        if now - last_ask >= 250 { pl_say("pos"); last_ask = now; }
        PopupEvent e = win.poll(60);
        if e.is_message() {
            String[] p = e.msg.split(";");
            String w = p[0] + "";
            if w == "pos" && p.len >= 4 {
                pos = popupcanvas_number(p[1] + ""); state = popupcanvas_number(p[2] + ""); len = popupcanvas_number(p[3] + "");
                seen = true;
                if stopped { state = 2; pos = 0; }
                else if state == 0 && now - started > 1500 { break; }              // the song ended
            }
            if w == "audio-error" { jerr << "afengine: " << e.msg.slice(12, e.msg.len) << "\n"; failed = true; break; }
        }
        if e.is_down() || (e.is_move() && dragging) {
            if (e.is_down() && e.y >= PL_BAR_Y - 14 && e.y <= PL_BAR_Y + 26) || dragging {
                dragging = true;
                i64 x = e.x - PL_BAR_X;
                if x < 0 { x = 0; }
                if x > PL_BAR_W { x = PL_BAR_W; }
                if len > 0 && !stopped && (e.is_down() || now - last_seek > 120) { pos = x * len / PL_BAR_W; pl_say("seek;" + stg(pos)); last_seek = now; }
            } else if e.is_down() {
                i64 b = pl_button_at(e.x, e.y);
                if b == 0 && !stopped { pos = pos - 10000; if pos < 0 { pos = 0; } pl_say("seek;" + stg(pos)); }
                if b == 1 { if stopped { pl_say("play;" + path); stopped = false; state = 1; started = now; } else if state == 2 { pl_say("resume"); state = 1; } else { pl_say("pause"); state = 2; } }
                if b == 2 { pl_say("stop"); stopped = true; state = 2; pos = 0; }
                if b == 3 && !stopped { pos = pos + 10000; if len > 0 && pos > len { pos = len; } pl_say("seek;" + stg(pos)); }
            }
        }
        if e.is_up() { dragging = false; }
        if e.is_key() {
            if e.key == ' ' { if stopped { pl_say("play;" + path); stopped = false; state = 1; started = now; } else if state == 2 { pl_say("resume"); state = 1; } else { pl_say("pause"); state = 2; } }
            if e.key == 1003 && !stopped { pos = pos + 10000; if len > 0 && pos > len { pos = len; } pl_say("seek;" + stg(pos)); }
            if e.key == 1004 && !stopped { pos = pos - 10000; if pos < 0 { pos = 0; } pl_say("seek;" + stg(pos)); }
        }
        pl_draw(@win, title, pos, len, state);
        win.present();
    }
    pl_say("stop");
    win.close();
    if failed { return 1; }
    return 0;
}
