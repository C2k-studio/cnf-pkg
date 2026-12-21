// history.j: the log of what ex did (the road to cnf): cnf history, cnf history undo.
// One line per event in NAME-OF-THE-FOLDER-OF-EX/.ex-history:  SECONDS ACTION NAME VERSION [OLD]
// ACTION: install | upgrade | unstall. `undo` takes the last line back (install -> unstall, unstall -> install); an upgrade is told, not undone.

i64 cmd_history(String[] a, String dir) {
    String[] ls = history_lines(dir);
    if a.len > 2 && a[2] == "undo" {
        if ls.len == 0 { jout << "nothing to undo: the history is empty" << nl; return 0; }
        String[] w = ls[ls.len - 1].split(" ");
        String act = w[1] + "";
        String name = w[2] + "";
        if act == "upgrade" { err("cnf: the last step was an upgrade of " + name + " (" + w[4] + " -> " + w[3] + "): an upgrade cannot be taken back yet\n"); return 1; }
        // the line is dropped first, so that the undo is not undone by itself
        String rest = "";
        for i in 0..(ls.len - 1) { rest.append(ls[i] + "\n"); }
        Fs::write_text(history_file(dir), rest);
        String[] av = arr(4);
        av.push("jc");
        if act == "install" { av.push("unstall"); av.push(name); jout << "undo: unstall " << name << nl; return tool_unstall(av, 2, dir); }
        av.push("install"); av.push(name); jout << "undo: install " << name << nl;
        return cmd_tool(av, 1);
    }
    if ls.len == 0 { jout << "the history is empty (cnf install / unstall / upgrade write to it)" << nl; return 0; }
    for i in 0..ls.len {
        String[] w = ls[i].split(" ");
        String when = w[0] + "";
        String line = "  " + stg(i + 1) + "  " + w[1] + " " + w[2];
        if w.len > 3 && w[3].len > 0 { line.append(" " + w[3]); }
        if w.len > 4 && w[4].len > 0 && w[1] == "upgrade" { line.append(" (from " + w[4] + ")"); }
        for wi in 4..w.len { if w[wi] == "from" && wi + 1 < w.len { line.append("  [taken from the repository " + w[wi + 1] + "]"); } }      // the repository of the owner of the tool (cnf update / install from its release)
        jout << line << "   t=" << when << nl;
    }
    return 0;
}
