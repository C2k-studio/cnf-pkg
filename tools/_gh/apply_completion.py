#!/usr/bin/env python3
"""apply_completion.py TOOL: adds `TOOL completion bash|zsh` (the same script as mailcli: it asks `TOOL --words` for the commands and flags) to a tool that has --words but no completion yet.
The block goes in front of the --words handler of main. Run again: nothing happens when the word completion is already in the source."""
import os, re, sys
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
t = sys.argv[1]
src = f"{root}/{t}/{t}.jex"
if not os.path.exists(src): print(t, "no source"); sys.exit(1)
s = open(src).read()
if '"completion"' in s: print(t, "has completion already"); sys.exit(0)
m = re.search(r'( *)if (\w+)\.len [<>=!]+ \d+ && \2\[1\] == "--words" \{', s)
if not m: print(t, "no --words handler found"); sys.exit(1)
ind, av = m.group(1), m.group(2)
fn = t.replace("-", "_")
LB, RB = "\\x7B", "\\x7D"
blk = f'''{ind}if {av}.len >= 2 && {av}[1] == "completion" {{
{ind}    String csh = "";
{ind}    if {av}.len >= 3 {{ csh = {av}[2] + ""; }}
{ind}    if csh != "bash" && csh != "zsh" {{ jerr << "{t}: completion bash|zsh\\n"; return 2; }}
{ind}    if csh == "zsh" {{ jout << "autoload -U +X bashcompinit && bashcompinit\\n"; }}
{ind}    jout << "_{fn}_complete() {LB}\\n    local cur=\\"${LB}COMP_WORDS[COMP_CWORD]{RB}\\" w\\n";
{ind}    jout << "    w=$({t} --words 2>/dev/null | awk -v pos=\\"$COMP_CWORD\\" -v dash=\\"${LB}cur:0:1{RB}\\" '\\n";
{ind}    jout << "        $1 == \\"cmd\\" && pos == 1 {LB} print $2 {RB}\\n";
{ind}    jout << "        $1 == \\"flag\\" && dash == \\"-\\" {LB} for (i = 3; i <= NF; i++) if ($i ~ /^-/) print $i {RB}')\\n";
{ind}    jout << "    COMPREPLY=($(compgen -W \\"$w\\" -- \\"$cur\\"))\\n{RB}\\n";
{ind}    jout << "complete -o default -F _{fn}_complete {t}\\n";
{ind}    return 0;
{ind}}}
'''
s = s[:m.start()] + blk + s[m.start():]
open(src, "w").write(s)
print(t, "completion added")
