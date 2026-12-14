// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// exai in the app of exshell: the app is the process that talks to the NPU, so the app is asked (through its socket, the library exapi):
// "npu info" and "npu faces PICTURE MODEL SIDE LEAST" ("image W H", then "face x y w h sure eye1x eye1y eye2x eye2y" in dots of the picture).

bool in_app() {
    String api = env_text("EXSHELL_API");
    String direct = env_text("EXAI_DIRECT");
    return api.len > 0 && direct.len == 0;
}

i64 whole_of(String s) {
    i64 v = 0;
    i64 sign = 1;
    for i in 0..s.len {
        if i == 0 && s[i] == '-' { sign = -1; continue; }
        if s[i] < '0' || s[i] > '9' || v > 100000000 { return 0; }
        v = v * 10 + (s[i] - '0');
    }
    return v * sign;
}

// the words that go to the app; "" and the text of the answer in `answer`, or why not
// (a String given to a function is the caller's own: what is added to it is seen there)
String ask_app(String[] words, String answer) {
    ExResult r = Ex::request(words);
    String said = r.text + "";
    if !r.ok {
        if said.contains("needs a word") || said.contains("unknown") || said.contains("there is no") { return "this app is too old for the NPU: cnf app update"; }
        return "the app: " + said;
    }
    answer.append(said);
    return "";
}

// looks for faces with the app; the faces in dots of the upright picture, its size in wide and high. "" when it worked
String faces_by_app(String picture, String model, i64 side, double least, Face[] out, i64^ wide, i64^ high) {
    String[] w = arr(8);
    w.push("npu"); w.push("faces"); w.push(ex_path(picture)); w.push(ex_path(model)); w.push(stg(side)); w.push(stg(percent(least)));
    String answer = "";
    String no = ask_app(w, answer);
    if no.len > 0 { return no; }
    String[] lines = answer.split("\n");
    wide[0] = 0; high[0] = 0;
    for i in 0..lines.len {
        String[] p = lines[i].split(" ");
        if p.len >= 3 && p[0] == "image" { wide[0] = whole_of(p[1]); high[0] = whole_of(p[2]); }
        if p.len >= 10 && p[0] == "face" {
            Face f;
            f.x = (double)whole_of(p[1]); f.y = (double)whole_of(p[2]); f.w = (double)whole_of(p[3]); f.h = (double)whole_of(p[4]);
            f.score = (double)whole_of(p[5]) / 100.0;
            f.eye_x1 = (double)whole_of(p[6]); f.eye_y1 = (double)whole_of(p[7]); f.eye_x2 = (double)whole_of(p[8]); f.eye_y2 = (double)whole_of(p[9]);
            out.push(f);
        }
    }
    if wide[0] <= 0 || high[0] <= 0 { return "the app gave an answer that cannot be read"; }
    return "";
}
