#!/usr/bin/env python3
"""apply_words.py TOOL: adds `--words` (made from the --help page of the built program) and a USAGE heading to the help of a tool with ONE job (no commands).
The words are written into the source once: run again only after the help changed."""
import os, re, subprocess, sys
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
t = sys.argv[1]
d = f"{root}/{t}"
src = f"{d}/{t}.jex"
s = open(src).read()
if '"--words"' in s: print(t, "has --words already"); sys.exit(0)
binp = [p for p in (f"{d}/_out/{t}", f"{d}/dist/{t}") if os.path.exists(p)]
r = subprocess.run([binp[0], "--help"], capture_output=True, text=True, stdin=subprocess.DEVNULL, timeout=10)
page = r.stdout + r.stderr
ver = subprocess.run([binp[0], "--version"], capture_output=True, text=True, stdin=subprocess.DEVNULL, timeout=10).stdout.split("\n")[0]
lines = []
for ln in page.split("\n"):
    m = re.match(r"^\s+(-{1,2}[A-Za-z][\w-]*)(?:[ ,]+(?:-{1,2}[\w-]+))*(?:\s+[A-Z][A-Z.|]*)?\s{2,}(.*)$", ln) or re.match(r"^\s+(-{1,2}[A-Za-z][\w-]*)\s+(.*)$", ln)
    if m and not ln.strip().startswith(t + " "):
        lines.append(("flag", m.group(1), m.group(2).strip()))
        continue
    m = re.match(r"^\s+" + re.escape(t) + r"\s+(\S.*?)(?:\s{2,}(.*))?$", ln)
    if m:
        first = m.group(1).split(" ")[0]
        desc = (m.group(2) or "").strip()
        after = ln.split(first, 1)[1] if first in ln else ""
        looks_cmd = re.match(r"^(\s{2,}|\s*$|\s+[A-Z\[<\-.])", after) is not None          # a command is followed by its arguments or by a gap, not by words of a sentence
        if looks_cmd and re.fullmatch(r"[a-z][a-z0-9-]{1,15}", first) and not any(c[0] == "cmd" and c[1] == first for c in lines):
            lines.append(("cmd", first, desc))                                  # a command: the word after the tool is a plain lower-case word
            rest = m.group(1)[len(first):].strip()
            if rest: lines.append(("arg", first, rest))
        else:
            lines.append(("arg", t, (m.group(1) + ("   " + m.group(2) if m.group(2) else "")).strip()))
if not lines: lines.append(("arg", t, "(see " + t + " --help)"))
def q(x): return x.replace("\\", "\\\\").replace('"', '\\"')
body = '        jout << "# ' + t + ' " << version() << "\\n";\n'
for k, n, x in lines[:40]:
    if k in ("cmd", "arg") and n != t: body += f'        jout << "{k:<5} {q(n):<10} {q(x)}\\n";\n'
    else: body += f'        jout << "{k:<5} {t:<8} {q(n) if k == "flag" else ""}{"  " if k == "flag" else ""}{q(x)}\\n";\n'
# the place: the first `String[] a = Env::args();` of main
m = re.search(r"(i64 main\(\)\s*\{\s*\n(?:.*\n)*?\s*String\[\] (a|av|args|argv) = Env::args\(\);\n)", s)
if not m: print(t, "no main/args found"); sys.exit(1)
av = m.group(2)
ins = f'    if {av}.len == 2 && {av}[1] == "--words" {{\n' + body + '        return 0;\n    }\n'
s = s[:m.end()] + ins + s[m.end():]
# USAGE heading after the title line of help()
h = re.search(r'(void help\(\)\s*\{\s*\n\s*jout << "[^\n]*?\\n\\n";\n)', s) or re.search(r'(void help\(\)\s*\{\s*\n\s*jout << "[^\n]*?\\n";\n)', s)
if h and "USAGE" not in s[h.start():h.start()+400]:
    s = s[:h.end()] + '    jout << "USAGE\\n";\n' + s[h.end():]
open(src, "w").write(s)
print(t, "words:", len(lines), "heading:", bool(h))
