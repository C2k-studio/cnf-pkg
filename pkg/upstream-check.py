#!/usr/bin/env python3
"""upstream-check.py [NAME...] [--bump] [--json]   (design 49 of the compiler repository)
Reads every recipe pkg/recipes/NAME.sh: the line `NAME=x; VER=y` (our version) and the line `# upstream: KIND ARGS` (where the newest version is told),
asks the upstream and prints a report:  jq  1.8.1 -> 1.8.2  NEWER.  It builds nothing and publishes nothing.
  --bump   writes the new VER into the recipe file of every package that has a newer upstream (a pull request is made of that change: the owner's merge is the word)
  --json   the report as JSON (for the workflow)
KINDS:  github-release OWNER/REPO [TAG-PREFIX]      the latest release (the prefix of the tag is taken off: jq-1.8.2 -> 1.8.2)
        html-link URL REGEX                          the highest version that the first group of REGEX matches in the links of the page
        sqlite-download URL                          the code of the amalgamation (3540100) becomes the version (3.54.1)
Exit code: 0 when all are up to date, 1 when some are newer, 2 when a check could not be made."""
import json, os, re, sys, urllib.request
HERE = os.path.dirname(os.path.abspath(__file__))
import ssl
def context():
    for f in (os.environ.get("SSL_CERT_FILE", ""), "/data/data/com.termux/files/usr/etc/tls/cert.pem", "/etc/ssl/certs/ca-certificates.crt"):
        if f and os.path.exists(f): return ssl.create_default_context(cafile=f)
    return ssl.create_default_context()
def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "cnf-pkg-upstream-check"})
    with urllib.request.urlopen(req, timeout=30, context=context()) as r: return r.read().decode("utf8", "replace")
def vkey(v): return [int(x) if x.isdigit() else 0 for x in re.split(r"[.\-]", v)]
def latest(kind, args):
    if kind == "github-release":
        repo = args[0]; pre = args[1] if len(args) > 1 else ""
        tag = json.loads(get("https://api.github.com/repos/%s/releases/latest" % repo))["tag_name"]
        return tag[len(pre):] if pre and tag.startswith(pre) else tag
    if kind == "html-link":
        page = get(args[0]); found = re.findall(args[1], page)
        return max(found, key=vkey).rstrip(".") if found else None
    if kind == "sqlite-download":
        m = re.findall(r"sqlite-autoconf-(\d{7})\.tar\.gz", get(args[0]))
        if not m: return None
        c = max(m); return "%d.%d.%d" % (int(c[0:1]), int(c[1:3]), int(c[3:5]))
    raise ValueError("unknown kind " + kind)
def recipes(names):
    out = []
    rd = os.environ.get("RECIPES_DIR") or os.path.join(HERE, "recipes")      # RECIPES_DIR: another folder (the test)
    for f in sorted(os.listdir(rd)):
        if not f.endswith(".sh") or f == "lib.sh": continue
        n = f[:-3]
        if names and n not in names: continue
        s = open(os.path.join(rd, f)).read()
        m = re.search(r"^NAME=(\S+?);\s*VER=(\S+?)(?:;|\s|$)", s, re.M)
        u = re.search(r"^# upstream:\s*(\S+)\s*(.*)$", s, re.M)
        out.append((n, m.group(2) if m else None, u.group(1) if u else None, u.group(2).split(" ") if u else [], os.path.join(rd, f)))
    return out
def main():
    a = sys.argv[1:]; bump = "--bump" in a; js = "--json" in a
    names = [x for x in a if not x.startswith("--")]
    rows = []; newer = 0; bad = 0
    for n, ours, kind, args, path in recipes(names):
        if kind is None: rows.append({"name": n, "ours": ours, "status": "no-upstream-line"}); continue
        try: up = latest(kind, args)
        except Exception as e: rows.append({"name": n, "ours": ours, "status": "error", "why": str(e)}); bad += 1; continue
        if not up: rows.append({"name": n, "ours": ours, "status": "error", "why": "no version found"}); bad += 1; continue
        st = "newer" if ours and vkey(up) > vkey(ours) else "same" if up == ours else "older"
        if st == "newer":
            newer += 1
            if bump:
                s = open(path).read(); s = s.replace("VER=" + ours, "VER=" + up, 1); open(path, "w").write(s)
        rows.append({"name": n, "ours": ours, "upstream": up, "status": st})
    if js: print(json.dumps(rows, indent=1))
    else:
        for r in rows:
            t = {"newer": "%s -> %s  NEWER", "same": "%s  up to date", "older": "%s  (upstream %s is older: ours may be a test build)"}.get(r["status"])
            if t and r["status"] == "newer": line = t % (r["ours"], r["upstream"])
            elif t and r["status"] == "same": line = t % r["ours"]
            elif t: line = t % (r["ours"], r["upstream"])
            else: line = r["status"] + (": " + r.get("why", "") if r["status"] == "error" else "")
            print("%-8s %s" % (r["name"], line))
    return 2 if bad else 1 if newer else 0
sys.exit(main())
