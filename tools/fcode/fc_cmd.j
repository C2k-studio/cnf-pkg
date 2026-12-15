// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// fcode: the commands, each with an id (the names of VS Code) and its older short name; keys, the menu and the bindings file use either.

String[] cmd_ids;
String[] cmd_olds;
String[] cmd_titles;

void command_register(String id, String title, String old_name) {
    cmd_ids.push(id + "");
    cmd_titles.push(title + "");
    cmd_olds.push(old_name + "");
}

void commands_init() {
    cmd_ids = arr(32); cmd_olds = arr(32); cmd_titles = arr(32);
    command_register("workbench.action.files.save", "Save", "save");
    command_register("workbench.action.quit", "Quit", "quit");
    command_register("actions.find", "Find", "find");
    command_register("editor.action.startFindReplaceAction", "Replace", "replace");
    command_register("workbench.action.gotoLine", "Go to line", "goto");
    command_register("editor.action.clipboardCopyAction", "Copy", "copy");
    command_register("editor.action.clipboardCutAction", "Cut", "cut");
    command_register("editor.action.clipboardPasteAction", "Paste", "paste");
    command_register("undo", "Undo", "undo");
    command_register("redo", "Redo", "redo");
    command_register("editor.action.selectAll", "Select all", "selectall");
    command_register("editor.action.deleteLines", "Delete line", "deleteline");
    command_register("editor.action.copyLinesDownAction", "Copy line down", "duplicate");
    command_register("workbench.action.showCommands", "Command palette", "palette");
    command_register("workbench.action.quickOpen", "Open a file", "quickopen");
    command_register("fcode.commandBar", "Command bar", "command");
    command_register("fcode.keys", "Keys help", "keys");
    command_register("editor.action.addSelectionToNextFindMatch", "Next same word", "addnext");
    command_register("workbench.action.toggleSidebarVisibility", "File tree", "filetree");
    command_register("editor.action.commentLine", "Comment line", "comment");
    command_register("editor.action.moveLinesUpAction", "Move line up", "lineup");
    command_register("editor.action.moveLinesDownAction", "Move line down", "linedown");
    command_register("workbench.action.tasks.build", "Compile", "compile");
    command_register("workbench.action.debug.run", "Run", "run");
    command_register("workbench.action.gotoSymbol", "Go to symbol (function, struct)", "symbols");
    command_register("editor.action.revealDefinition", "Go to definition", "definition");
    command_register("editor.action.referenceSearch.trigger", "Find every place of the word (references)", "references");
    command_register("workbench.action.nextEditor", "Next file", "nexttab");
    command_register("workbench.action.previousEditor", "Previous file", "prevtab");
    command_register("workbench.action.closeActiveEditor", "Close file", "closetab");
}

String[] command_ids() {
    String[] r = arr(cmd_ids.len + 1);
    for i in 0..cmd_ids.len { r.push(cmd_ids[i] + ""); }
    return r;
}
String command_title(String id) {
    for i in 0..cmd_ids.len { if cmd_ids[i] == id { return cmd_titles[i] + ""; } }
    return "";
}
// the short name of a command given by its id or by the short name itself
String command_old(String name) {
    for i in 0..cmd_ids.len { if cmd_ids[i] == name { return cmd_olds[i] + ""; } }
    return name + "";
}
bool run_command(String name) { String act = command_old(name); return do_action(act); }

bool do_action(String act) {
    if act == "filetree" { tree_toggle(); return true; }
    if act == "addnext" { add_next_same(); return true; }
    if act == "comment" { comment_lines(); return true; }
    if act == "lineup" { move_line(0 - 1); return true; }
    if act == "linedown" { move_line(1); return true; }
    if act == "replace" { replace_ask(); return true; }
    if act == "palette" { palette(); return true; }
    if act == "symbols" { symbols_pick(); return true; }
    if act == "definition" { definition_go(); return true; }
    if act == "references" { references_pick(); return true; }
    if act == "quickopen" { quick_open(); return true; }
    if act == "nexttab" { buffer_step(1); return true; }
    if act == "prevtab" { buffer_step(0 - 1); return true; }
    if act == "closetab" { buffer_close(); return true; }
    if act == "compile" || act == "run" || act == "buildrun" || act == "nexterror" || act == "examples" || act == "keys" || act == "about" { menu_do(act); return true; }
    if act == "save" { save(); return true; }                                // Ctrl-S
    if act == "quit" {                                              // Ctrl-Q
        if any_dirty() && quit_asked == 0 { msg = "unsaved changes: Ctrl-Q again quits without saving"; quit_asked = 1; return true; }
        quit_asked = 2;
        return true;
    }
    if act == "selectall" {                                         // Ctrl-A: select all
        sel = true; ay = 0; ax = 0; cy = lines.len - 1; cx = lines[cy].len;
        return true;
    }
    if act == "copy" {                                              // Ctrl-C: copy (the line when nothing is selected)
        if sel { set_clip(selected_text()); msg = "copied"; }
        else { set_clip(lines[cy] + "\n"); msg = "line copied"; }
        return true;
    }
    if act == "undo" { undo_step(false); return true; }
    if act == "redo" { undo_step(true); return true; }
    if act == "cut" {
        begin_edit(0);                                               // Ctrl-X: cut
        if sel { set_clip(selected_text()); delete_selection(); msg = "cut"; }
        else { set_clip(lines[cy] + "\n"); remove_line(cy); if cy >= lines.len { cy = lines.len - 1; } cx = 0; dirty = true; msg = "line cut"; }
        return true;
    }
    if act == "paste" {
        begin_edit(0);                                             // Ctrl-V: paste
        if Ex::inside() {                                          // in the app of cmf: the clipboard of the phone (what was copied outside too)
            String sys = Ex::paste();
            if sys.len > 0 { clip = sys; }
        }
        if clip.len > 0 { insert_text(clip); msg = "pasted"; }
        return true;
    }
    if act == "deleteline" {
        begin_edit(0);                                        // Ctrl-K: delete the line
        remove_line(cy);
        if cy >= lines.len { cy = lines.len - 1; }
        cx = 0;
        dirty = true;
        return true;
    }
    if act == "duplicate" {
        begin_edit(0);                                         // Ctrl-D: copy the line below
        insert_line(cy + 1, lines[cy]);
        cy += 1;
        dirty = true;
        return true;
    }
    if act == "find" {                                              // Ctrl-F: find
        String w = ask("find: ");
        if w.len == 0 && find_term.len > 0 { w = find_term + ""; }          // Ctrl-F and Enter: the same word again, the next place
        if w.len > 0 { find_next(w, cy, cx + 1); }
        return true;
    }
    if act == "command" { command_bar(); return true; }
    if act == "goto" {                                              // Ctrl-G: go to a line
        String g = ask("line: ");
        if g.len > 0 {
            i64 n = number_of(g, cy + 1);
            if n < 1 { n = 1; }
            if n > lines.len { n = lines.len; }
            move_to(n - 1, 0, false);
        }
        return true;
    }
    return false;
}
