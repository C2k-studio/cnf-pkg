// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// fcode: the mouse (a part of fcode.jex, imported in the order of the old file)

// ---------------------------------------------------------------- the mouse
void mouse_pos(i64^ yy, i64^ xx) {
    i64 y = top + m_y - 1 - row_off();
    if y >= lines.len { y = lines.len - 1; }
    if y < 0 { y = 0; }
    i64 col = m_x - 1 - gutter() + left;
    if col < 0 { col = 0; }
    yy[0] = y;
    xx[0] = byte_at_col(lines[y], col);
}

i64 wheel_ns;                         // the time of the last wheel event
i64 wheel_run;                        // how many wheel events came one after the other

void on_mouse() {
    if !mouse_on { return; }
    if m_btn == 64 || m_btn == 65 {                               // the wheel, or a vertical drag, scrolls up/down (the cursor stays)
        // the speed of the swipe: events that come close together scroll more lines (3 for a slow one, up to 12 for a fast one)
        i64 now_ns = Time::mono_ns();
        if now_ns - wheel_ns > 250000000 { wheel_run = 0; } else { wheel_run += 1; }
        wheel_ns = now_ns;
        i64 lines_now = 3 + wheel_run;
        if lines_now > 12 { lines_now = 12; }
        if m_btn == 64 { top -= lines_now; } else { top += lines_now; }
        if top < 0 { top = 0; }
        if top > lines.len - 1 { top = lines.len - 1; }
        free_scroll = true;
        return;
    }
    if m_btn == 66 || m_btn == 67 {                               // a sideways drag, or the tilt wheel, scrolls left/right: a line too wide for the phone's screen
        if m_btn == 66 { left -= 6; } else { left += 6; }
        if left < 0 { left = 0; }
        free_scroll = true;
        return;
    }
    if helpbar && m_y == rows - 1 {                               // a tap on a hint of the line of keys does what the key does
        if m_press && m_btn == 0 {
            for hi in 0..hb_act.len { if m_x > hb_x0[hi] && m_x <= hb_x1[hi] + 1 { do_action(hb_act[hi] + ""); return; } }
        }
        return;
    }
    if tab_rows() > 0 && m_y == row_off() { if m_press { tab_click(m_x); } return; }
    if m_y > text_rows_count() + row_off() || m_y <= row_off() { return; }      // the bar, the log, the lines of keys and of status
    i64 y = 0;
    i64 x = 0;
    mouse_pos(@y, @x);
    if m_btn == 0 && m_press {
        i64 now = Time::now_ms();
        if now - click_time < 400 && y == click_y && x == click_x {   // a double click takes the word
            String l = lines[y];
            i64 a = x;
            i64 b = x;
            while a > 0 && is_word(l[a - 1] & 255) { a -= 1; }
            while b < l.len && is_word(l[b] & 255) { b += 1; }
            if b > a { sel = true; ay = y; ax = a; cy = y; cx = b; }
        } else {
            move_to(y, x, false);
        }
        click_time = now;
        click_y = y;
        click_x = x;
    } else if m_btn == 32 && m_press {                           // a drag with the button held selects from the place of the click
        if !sel { sel = true; ay = click_y; ax = click_x; }
        cy = y;
        cx = x;
    }
}

// ( ) [ ] { } " ' : typing the first one closes it; typing the closing one when it is the next character only steps over it.
// Returns true when the key was taken here.
bool type_pair(i64 c) {
    String line = lines[cy];
    i64 next = 0;
    if cx < line.len { next = line[cx] & 255; }
    i64 prev = 0;
    if cx > 0 { prev = line[cx - 1] & 255; }
    if !sel && (c == ')' || c == ']' || c == '}' || c == '"' || c == 39) && next == c {
        cx += 1;
        return true;
    }
    String closer = "";
    if c == '(' { closer = ")"; }
    else if c == '[' { closer = "]"; }
    else if c == '{' { closer = "}"; }
    else if (c == '"' || c == 39) && !is_word(prev) && !is_word(next) {
        closer = "";
        closer.push((char)c);
    }
    if closer.len == 0 { return false; }
    if sel { return false; }
    String open = "";
    open.push((char)c);
    insert_text(open + closer);
    cx -= 1;
    return true;
}
