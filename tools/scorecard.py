#!/usr/bin/env python3
"""scorecard.py: the quality standard of the charter (orders/ECOSYSTEM.md section 5, EC-1) measured for every tool of tools.txt.
Static items are done for every tool; the items that need the program (smoke, UTF-8, pipes, exit codes, --help, --version) are done only when the
program is on the PATH (installed by cnf) and are `unknown` otherwise. Read only: it changes nothing. Usage: python3 -I tools/scorecard.py [--md] [--detail] [--bin DIR] [--jbox PATH].
--bin DIR: the programs built from tools/NAME/NAME.jex are in DIR (a program of the same NAME on the PATH is only used when its --version says our version: cal, du, less, tar, xxd ... exist on a phone as system programs)."""
import glob, os, re, shutil, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BIN = sys.argv[sys.argv.index('--bin') + 1] if '--bin' in sys.argv else None
SRC = ('.j', '.jex')
HARD = re.compile(r'/data/data/com\.termux|/sdcard|/system/bin|/system/')

def tools():
    out = []
    for l in open(os.path.join(ROOT, 'tools.txt'), encoding='utf-8'):
        if l.startswith('#') or '|' not in l: continue
        out.append(l.split('|')[0].strip())
    return out

def versions():
    d = {}
    for l in open(os.path.join(ROOT, 'versions.txt'), encoding='utf-8'):
        p = l.split()
        if len(p) >= 2: d[p[0]] = p[1]
    return d

def first_heading(path):
    try:
        for l in open(path, encoding='utf-8', errors='replace'):
            if l.startswith('## ') and re.search(r'\d+\.\d+', l): return re.search(r'\d+(?:\.\d+)+', l).group(0)      # the first heading with a version ("## Unreleased" is skipped)
    except OSError: pass
    return None

def run(cmd, inp=None):
    try:
        r = subprocess.run(cmd, input=inp, stdin=None if inp else subprocess.DEVNULL, capture_output=True, text=True, timeout=5)
        return r.returncode, r.stdout, r.stderr
    except Exception as e:
        return None, '', str(e)

def score(name, ver):
    d = os.path.join(ROOT, 'tools', name)
    row = {}
    # (7) documentation
    row['docs'] = ('yes', 'tools/%s/README.md' % name) if os.path.isfile(os.path.join(d, 'README.md')) else ('no', 'no tools/%s/README.md' % name)
    # (8) a test suite that runs without a phone: a test file in the folder
    tests = [os.path.basename(p) for p in glob.glob(os.path.join(d, 'test*')) + glob.glob(os.path.join(d, '*_test*'))]
    row['tests'] = ('yes', ', '.join(sorted(tests)[:3])) if tests else ('no', 'no test* file in tools/%s/' % name) if os.path.isdir(d) else ('unknown', 'no source folder here')
    # (10) versioning: VERSION = versions.txt = first heading of CHANGELOG.md
    v_file = open(os.path.join(d, 'VERSION')).read().strip() if os.path.isfile(os.path.join(d, 'VERSION')) else None
    v_chg = first_heading(os.path.join(d, 'CHANGELOG.md'))
    got = {x for x in (ver, v_file, v_chg) if x}
    if v_file is None and v_chg is None: row['version'] = ('unknown', 'no VERSION and no CHANGELOG.md here (versions.txt says %s)' % ver)
    elif len(got) == 1 and v_file and v_chg: row['version'] = ('yes', 'VERSION = versions.txt = CHANGELOG = %s' % ver)
    else: row['version'] = ('no', 'versions.txt %s, VERSION %s, CHANGELOG %s' % (ver, v_file, v_chg))
    # (9) android-only calls in the source
    hits = 0; lines = 0
    for p in glob.glob(os.path.join(d, '**', '*'), recursive=True):
        if p.endswith(SRC) and os.path.isfile(p):
            t = open(p, encoding='utf-8', errors='replace').read().split('\n'); lines += len(t)
            hits += sum(1 for l in t if HARD.search(l))
    if lines == 0: row['arch'] = ('unknown', 'no Jex source here')
    else: row['arch'] = ('yes', '%d lines, 0 Android-only paths' % lines) if hits == 0 else ('no', '%d lines, %d lines with an Android-only path' % (lines, hits))
    # static look for --help / --version in the source
    txt = ''
    for p in glob.glob(os.path.join(d, '*')):
        if p.endswith(SRC): txt += open(p, encoding='utf-8', errors='replace').read()
    sh, sv = '--help' in txt, '--version' in txt
    row['helpver_static'] = ('yes' if sh and sv else 'no' if txt else 'unknown', '--help %s, --version %s in the source' % ('found' if sh else 'not found', 'found' if sv else 'not found') if txt else 'no Jex source here')
    # runtime items only when the program is installed
    exe = None
    if BIN and os.path.isfile(os.path.join(BIN, name)): exe = os.path.join(BIN, name)      # --bin DIR: the tools built from the source of this repository
    if exe is None: exe = shutil.which(name)
    ours = False
    if exe:                                                 # a program of that NAME on the PATH may be the system's (cal, du, less, tar, xxd ...): it counts only when its --version names our version
        rc0, out0, err0 = run([exe, '--version'])
        ours = bool(ver) and ver in (out0 + err0)
    if exe and not ours:
        for k in ('version_run', 'help_run', 'words_run', 'exit_bad_option'): row[k] = ('unknown', '%s on the PATH is not ours (its --version does not say %s): not measured' % (exe, ver))
    elif exe:
        rc, out, err = run([exe, '--version'])
        row['version_run'] = ('yes' if rc == 0 and out.strip() else 'no', '%s --version -> rc %s, %d bytes on stdout' % (name, rc, len(out)))
        rc, out, err = run([exe, '--help'])
        row['help_run'] = ('yes' if rc == 0 and out.strip() else 'no', '%s --help -> rc %s, %d bytes on stdout' % (name, rc, len(out)))
        rc, out, err = run([exe, '--words'])
        row['words_run'] = ('yes' if rc == 0 and out.split('\n')[0] == '# %s %s' % (name, ver) else 'no', '%s --words -> rc %s, first line %r (want "# %s %s")' % (name, rc, out.split('\n')[0][:40], name, ver))
        rc, out, err = run([exe, '--no-such-option-xyz'])
        row['exit_bad_option'] = ('yes' if rc == 2 else 'no', '%s --no-such-option-xyz -> rc %s (the standard says 2)' % (name, rc))
    else:
        for k in ('version_run', 'help_run', 'words_run', 'exit_bad_option'): row[k] = ('unknown', '%s is not installed on this PATH' % name)
    return row

def main():
    vs = versions()
    names = tools()
    table = {n: score(n, vs.get(n)) for n in names}
    cols = ['docs', 'tests', 'version', 'arch', 'helpver_static', 'version_run', 'help_run', 'words_run', 'exit_bad_option']
    if '--md' in sys.argv:
        print('| tool | ' + ' | '.join(cols) + ' | no |'); print('|---|' + '---|' * (len(cols) + 1))
        for n in names:
            r = table[n]; no = sum(1 for c in cols if r[c][0] == 'no')
            print('| %s | ' % n + ' | '.join(r[c][0] for c in cols) + ' | %d |' % no)
    else:
        for n in names:
            r = table[n]
            print(n, ' '.join('%s=%s' % (c, r[c][0]) for c in cols))
    tot = {c: {'yes': 0, 'no': 0, 'unknown': 0} for c in cols}
    for n in names:
        for c in cols: tot[c][table[n][c][0]] += 1
    print('\ntotals (yes/no/unknown of %d tools):' % len(names))
    for c in cols: print('  %-16s %3d / %3d / %3d' % (c, tot[c]['yes'], tot[c]['no'], tot[c]['unknown']))
    if '--detail' in sys.argv:
        for n in names:
            for c in cols: print('%s|%s|%s|%s' % (n, c, table[n][c][0], table[n][c][1]))


# ---------------------------------------------------------------- the commands of jbox (EC-1, the second half of the table)
UTF8 = "\u00e9 \u0e01 \U0001F600\n"                 # e-acute, a Thai letter, an emoji
TEXT_FILTERS = {            # command: (arguments, what the output must be for UTF8 as input; written by hand)
    'cat': ([], UTF8), 'head': (['-n', '1'], UTF8), 'tail': (['-n', '1'], UTF8), 'tac': ([], UTF8), 'tee': ([], UTF8),
    'sort': ([], UTF8), 'uniq': ([], UTF8), 'fold': ([], UTF8), 'paste': ([], UTF8),
    'rev': ([], UTF8[:-1][::-1] + "\n"),               # reversed by letters (code points), not by bytes
    'wc': (['-c'], "12\n"),                             # 2 + 1 + 3 + 1 + 4 + 1 bytes
}

def jbox_commands(jbox):
    out = run([jbox, '--help'])[1]
    for l in out.split('\n'):
        if l.startswith('jbox commands:'): return l.split(':', 1)[1].split()
    return []

def jbox_table(jbox):
    rows = []
    for c in jbox_commands(jbox):
        r = {}
        rc, out, err = run([jbox, c, '--help'])
        r['help'] = ('yes' if rc == 0 and out.strip() else 'no', '%s %s --help -> rc %s, %d bytes' % (jbox, c, rc, len(out)))
        rc, out, err = run([jbox, c, '--version'])
        r['version'] = ('yes' if rc == 0 and out.strip() else 'no', '%s %s --version -> rc %s, %d bytes' % (jbox, c, rc, len(out)))
        rc, out, err = run([jbox, c, '--no-such-option-xyz'])
        r['bad_option'] = ('yes' if rc == 2 else 'no', '%s %s --no-such-option-xyz -> rc %s (the standard says 2)' % (jbox, c, rc))
        if c in TEXT_FILTERS:
            args, want = TEXT_FILTERS[c]
            rc, out, err = run([jbox, c] + args, inp=UTF8)
            r['utf8'] = ('yes' if rc == 0 and out == want else 'no', 'printf of e-acute, Thai, emoji | %s %s %s -> rc %s, %r' % (jbox, c, ' '.join(args), rc, out))
        else: r['utf8'] = ('unknown', 'no automatic case for %s' % c)
        rows.append((c, r))
    return rows

def jbox_main(jbox):
    rows = jbox_table(jbox)
    cols = ['help', 'version', 'bad_option', 'utf8']
    print('| command | ' + ' | '.join(cols) + ' | no |'); print('|---|' + '---|' * (len(cols) + 1))
    for c, r in rows: print('| %s | ' % c + ' | '.join(r[k][0] for k in cols) + ' | %d |' % sum(1 for k in cols if r[k][0] == 'no'))
    print('\njbox: %d commands; yes / no / unknown:' % len(rows))
    for k in cols:
        print('  %-11s %3d / %3d / %3d' % (k, *[sum(1 for _, r in rows if r[k][0] == v) for v in ('yes', 'no', 'unknown')]))
    if '--detail' in sys.argv:
        for c, r in rows:
            for k in cols: print('%s|%s|%s|%s' % (c, k, r[k][0], r[k][1]))

if __name__ == '__main__':
    if '--jbox' in sys.argv: jbox_main(sys.argv[sys.argv.index('--jbox') + 1])
    else: main()
