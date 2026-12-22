#!/usr/bin/env python3
"""repeats.py: what the tools repeat (EC-2, the input of the design of libjex). Read only.
Finds the functions of tools/*/*.j and *.jex that appear in more than one tool: by name, and by a hash of the text with the spaces and comments removed
(identical copies) and says which ones a library of Jcmp-libs/libs or Jcmp/Library already has under the same name.
Usage: python3 -I tools/repeats.py [--md]"""
import glob, hashlib, os, re, sys, collections

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HOME = os.path.expanduser('~')
DEF = re.compile(r'^(?:pub\s+)?[A-Za-z_][\w<>\[\],:]*\s+([a-z_][a-z0-9_]*)\s*\(([^)]*)\)\s*\{\s*(?://.*)?$')

def functions(path):
    ls = open(path, encoding='utf-8', errors='replace').read().split('\n')
    out = []
    i = 0
    while i < len(ls):
        m = DEF.match(ls[i])
        if m and not ls[i].startswith((' ', '\t')):
            depth = 0; j = i; body = []
            while j < len(ls):
                body.append(ls[j]); depth += ls[j].count('{') - ls[j].count('}')
                if depth <= 0 and j > i or (depth <= 0 and '}' in ls[j]): break
                j += 1
            txt = re.sub(r'//.*', '', '\n'.join(body)); txt = re.sub(r'\s+', '', txt)
            out.append((m.group(1), i + 1, len(body), hashlib.md5(txt.encode()).hexdigest()[:8]))
            i = j + 1
        else: i += 1
    return out

def library_names():
    names = collections.defaultdict(set)
    for base, tag in ((os.path.join(HOME, 'Jcmp-libs', 'libs'), 'libs'), (os.path.join(HOME, 'Jcmp', 'Library'), 'Library'), (os.path.join(HOME, 'Jcmp', 'std'), 'std')):
        for p in glob.glob(os.path.join(base, '*.j')):
            for n, _, _, _ in functions(p): names[n].add('%s/%s' % (tag, os.path.basename(p)))
    return names

def main():
    fn = collections.defaultdict(list)                      # name -> [(tool, file, line, lines, hash)]
    for p in sorted(glob.glob(os.path.join(ROOT, 'tools', '*', '*.j')) + glob.glob(os.path.join(ROOT, 'tools', '*', '*.jex'))):
        tool = p.split(os.sep)[-2]
        for n, ln, size, h in functions(p): fn[n].append((tool, os.path.relpath(p, ROOT), ln, size, h))
    libs = library_names()
    rows = []
    for n, lst in fn.items():
        tools = sorted({x[0] for x in lst})
        if len(tools) < 2: continue
        hashes = collections.Counter(x[4] for x in lst)
        biggest = max(x[3] for x in lst)
        rows.append((len(tools) * biggest, n, tools, len(hashes), biggest, lst[0], sorted(libs.get(n, []))))
    rows.sort(key=lambda r: -r[0])
    print('functions in %d tools: %d names, %d appear in 2 or more tools' % (len({x[0] for l in fn.values() for x in l}), len(fn), len(rows)))
    print('| function | tools | different texts | lines (largest) | example | already in a library |')
    print('|---|---|---|---|---|---|')
    for score, n, tools, nh, biggest, ex, lb in rows:
        print('| `%s` | %d (%s) | %d | %d | `%s:%d` | %s |' % (n, len(tools), ', '.join(tools[:5]) + ('...' if len(tools) > 5 else ''), nh, biggest, ex[1], ex[2], ', '.join(lb) if lb else 'no'))

if __name__ == '__main__':
    main()
