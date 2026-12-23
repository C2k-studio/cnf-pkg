# awk test: each program runs in gawk (the outside check) and in ours on the same input; the standard output and the exit code must be the same.
# Only what POSIX awk has is tested (the not-done things of README.md are not here). Programs whose output depends on the order of `for (k in a)` sort in awk.
import os, shutil, subprocess, sys, tempfile
ME = os.path.abspath(sys.argv[1]); GAWK = shutil.which('gawk') or shutil.which('awk')
T = tempfile.mkdtemp()
open(T + '/data.txt', 'w').write('alice 30 paris\nbob 25 rome\ncarol 41 paris\ndave 19 berlin\n\neve 33 rome extra\n')
open(T + '/nums.txt', 'w').write('3\n10\n2.5\n-7\n1e2\n0x10\n abc\n')
open(T + '/csv.txt', 'w').write('a,b,c\n1,2,3\nx,,z\n')
S = 'data.txt'
cases = [
 ('print fields', "{ print $1, $3 }", S),
 ('NF and last field', "{ print NF, $NF }", S),
 ('NR and a pattern', "NR % 2 == 0 { print NR, $0 }", S),
 ('regex pattern', "/paris/", S),
 ('negated regex', "!/paris/ { print $1 }", S),
 ('match operator', '$3 ~ /^r/ { print $1 }', S),
 ('not match', '$3 !~ /^r/ { n++ } END { print n }', S),
 ('range', "/bob/,/dave/ { print $1 }", S),
 ('BEGIN and END', 'BEGIN { print "start" } { n++ } END { print n, "lines" }', S),
 ('sum', '{ s += $2 } END { print s, s / NR }', S),
 ('printf formats', '{ printf "%-8s|%5d|%s\\n", $1, $2, $3 }', S),
 ('printf floats', 'BEGIN { printf "%.3f %e %g %5.1f|%-8.2f|%08.3f\\n", 3.14159265, 12345.678, 0.0001234, 2.55, 1.005, -3.5 }', None),
 ('printf %c %o %x %X %%', 'BEGIN { printf "%c%c %o %x %X %% %5s|%-5s|%.2s\\n", 65, "hello", 64, 255, 255, "ab", "cd", "xyz" }', None),
 ('printf %i %u and flags', 'BEGIN { printf "%+d % d %05d %-5d| %i %u\\n", 5, 5, 42, 42, 7, 3 }', None),
 ('number output', 'BEGIN { print 1/3, 100000 * 100000, 0.1 + 0.2, 1e6, 1e-5, 123456789, 2^53, -0.5 }', None),
 ('integer division', 'BEGIN { print 7 / 2, int(7 / 2), -7 % 3, 7 % -3, int(-3.9) }', None),
 ('string functions', 'BEGIN { s = "Hello, World"; print length(s), toupper(s), tolower(s), substr(s, 8), substr(s, 1, 5), substr(s, 0, 3), substr(s, -1, 3), index(s, "World"), index(s, "xyz") }', None),
 ('substr edges', 'BEGIN { s = "abcdef"; print substr(s, 2, 100) "|" substr(s, 7) "|" substr(s, 3, 0) "|" substr(s, 1.5, 2.3) }', None),
 ('split default', 'BEGIN { n = split("a b  c", p); print n, p[1], p[2], p[3] }', None),
 ('split char and regex', 'BEGIN { n = split("a:b:c", p, ":"); m = split("x1y22z", q, /[0-9]+/); print n, p[3], m, q[1], q[2], q[3] }', None),
 ('split empty', 'BEGIN { n = split("", p); print n, length(p) }', None),
 ('sub and gsub', 'BEGIN { s = "banana"; t = s; n = gsub(/an/, "[&]", t); u = s; sub(/a/, "A", u); print n, t, u, s }', None),
 ('gsub empty matches', 'BEGIN { s = "abc"; gsub(/x*/, "-", s); print s; t = "abc"; gsub(/b*/, "-", t); print t }', None),
 ('gsub anchors and escapes', 'BEGIN { s = "a.b.c"; gsub(/\\./, "\\\\&", s); print s; t = "aaa"; gsub(/^a/, "X", t); print t; u = "hello"; gsub(/l/, "\\\\\\\\&", u); print u }', None),
 ('sub on a field', '{ sub(/[0-9]+/, "N", $2); print }', S),
 ('gsub on $0', '{ gsub(/a/, "A"); print }', S),
 ('match', 'BEGIN { print match("foobar", /o+/), RSTART, RLENGTH; print match("abc", /x/), RSTART, RLENGTH }', None),
 ('sprintf', 'BEGIN { s = sprintf("%03d-%s", 7, "x"); print s, length(s) }', None),
 ('arrays count words', '{ for (i = 1; i <= NF; i++) c[$i]++ } END { for (w in c) print w, c[w] | "sort" }', S),
 ('arrays in', 'BEGIN { a["x"] = 1; if ("x" in a) print "yes"; if (!("y" in a)) print "no"; delete a["x"]; if (!("x" in a)) print "gone" }', None),
 ('array of arrays by subsep', 'BEGIN { a[1,2] = "p"; for (k in a) { split(k, q, SUBSEP); print q[1], q[2], a[k] } if ((1,2) in a) print "in" }', None),
 ('delete all', 'BEGIN { a[1]; a[2]; a[3]; n = 0; for (k in a) n++; print n; delete a; n = 0; for (k in a) n++; print n }', None),
 ('for loop and while', 'BEGIN { for (i = 1; i <= 3; i++) s = s i; while (j < 3) { j++; t = t j }; do { k++ } while (k < 5); print s, t, k }', None),
 ('break and continue', 'BEGIN { for (i = 1; i <= 10; i++) { if (i % 2) continue; if (i > 6) break; printf "%d ", i } print "" }', None),
 ('next', 'NR == 2 { next } { print NR }', S),
 ('exit code', 'BEGIN { print "a"; exit 3 } END { print "end" }', None),
 ('exit in the middle', '{ print; if (NR == 2) exit } END { print "done" }', S),
 ('ternary and logic', 'BEGIN { x = 5; print (x > 3 ? "big" : "small"), (x > 3 && x < 10), (x < 3 || x == 5), !x, !0 }', None),
 ('comparison of fields', '$2 > 29 { print $1 }', S),
 ('string vs number comparison', 'BEGIN { print ("10" < "9"), (10 < 9), ("abc" < "abd"), (2 < "10") }', None),
 ('field strnum comparison', '{ if ($1 > 5) print "gt"; else print "le" }', 'nums.txt'),
 ('uninitialized', 'BEGIN { print x + 0, "[" x "]", length(x), (x == 0), (x == "") }', None),
 ('increment', 'BEGIN { x = 5; y = x++ + ++x; print x, y; z = x--; print z, x }', None),
 ('compound assign', 'BEGIN { x = 10; x += 5; x -= 3; x *= 2; x /= 4; x %= 4; x ^= 3; print x }', None),
 ('power', 'BEGIN { print 2^10, 2**3, 2^0.5, (-2)^3, 2^-1 }', None),
 ('concatenation and precedence', 'BEGIN { print 1 " " 2, 1 + 2 " " 3 * 4, -1 " " -2 }', None),
 ('unary minus and power', 'BEGIN { print -2^2, !1 + 1, 2 - -2 }', None),
 ('OFS and $1=$1', 'BEGIN { OFS = "-" } { $1 = $1; print }', S),
 ('change a field', '{ $2 = $2 + 1; print }', S),
 ('assign beyond NF', '{ $6 = "z"; print; print NF }', 'csv.txt'),
 ('set NF', '{ NF = 2; print; print NF }', S),
 ('$0 assign', '{ $0 = "x y z"; print NF, $2 }', S),
 ('-F comma', '-F,|{ print $2 }', 'csv.txt'),
 ('-F tab text and regex', '-F[,:]|{ print $1 "|" $3 }', 'csv.txt'),
 ('FS in BEGIN', 'BEGIN { FS = "," } { print NF ":" $3 }', 'csv.txt'),
 ('-v variable', '-vx=5|BEGIN { print x * 2 }', None),
 ('-v escapes', '-vs=a\\tb|BEGIN { print s }', None),
 ('var=value operand', '{ print x, $1 }', 'x=7 data.txt x=8 data.txt'),
 ('FILENAME and FNR', 'FNR == 1 { print FILENAME, NR, FNR }', 'data.txt csv.txt'),
 ('getline plain', 'NR == 1 { getline; print "after getline:", $1, NR }', S),
 ('getline var', 'NR == 1 { getline x; print "x=" x, $1, NR }', S),
 ('getline from file', 'BEGIN { while ((getline line < "csv.txt") > 0) n++; print n }', None),
 ('print > file and cat', '{ print $1 > "out.txt" } END { close("out.txt"); while ((getline l < "out.txt") > 0) print "got", l }', S),
 ('printf with no newline', 'BEGIN { printf "a"; printf "b\\n" }', None),
 ('ORS and print list', 'BEGIN { ORS = "!"; print "a", "b"; print "c" }', None),
 ('regex dynamic', 'BEGIN { re = "^[a-c]"; print ("apple" ~ re), ("dog" ~ re) }', None),
 ('regex classes', 'BEGIN { print ("abc123" ~ /^[[:alpha:]]+[[:digit:]]+$/), ("ab c" ~ /[[:space:]]/), match("x  y", /[[:blank:]]+/), RLENGTH }', None),
 ('regex alternation and groups', 'BEGIN { print match("xabcabcy", /(abc)+/), RLENGTH; print ("cat" ~ /^(cat|dog)$/), ("bird" ~ /^(cat|dog)$/) }', None),
 ('regex repetition', 'BEGIN { print ("aaa" ~ /^a{2,3}$/), ("a" ~ /^a{2,3}$/), ("ab" ~ /^ab?c*$/) }', None),
 ('int and math', 'BEGIN { print int(3.9), int(-3.9), int("12abc"), sqrt(16), exp(0), log(1), sin(0), cos(0), atan2(0, -1) }', None),
 ('string to number', 'BEGIN { print "3x" + 1, "0x10" + 0, ".5" + 0, "+4" + 0, "1e2" + 0, " 7 " + 0, "abc" + 0 }', None),
 ('print > stdout /dev/stdout', 'BEGIN { print "x" > "/dev/stdout"; print "y" }', None),
 ('semicolons and newlines', 'BEGIN {\n  x = 1\n  y = 2; z = 3\n  if (x < y)\n    print "lt"\n  else\n    print "ge"\n  print x y z\n}', None),
 ('if else chain', '{ if ($2 < 20) print $1, "young"; else if ($2 < 35) print $1, "mid"; else print $1, "old" }', S),
 ('multiple patterns', '/paris/ { p++ } /rome/ { r++ } END { print p, r }', S),
 ('empty lines', 'NF == 0 { print "blank at", NR }', S),
 ('length without parens', '{ print length }', S),
 ('printf reuse of %s with numbers', 'BEGIN { printf "%s %s %s\\n", 1.5, 100, 1e3; printf "%d\\n", "12abc" }', None),
 ('CONVFMT', 'BEGIN { CONVFMT = "%.2g"; a = 3.14159; b = a ""; print b }', None),
 ('large loop', 'BEGIN { for (i = 0; i < 20000; i++) s += i; print s }', None),
 ('division by zero', 'BEGIN { print 1 / 0 }', None),
 ('syntax error exit', 'BEGIN { print ( }', None),
 ('command pipe getline', 'BEGIN { while (("echo a; echo b" | getline l) > 0) print "got", l }', None),
 ('command pipe getline into $0', 'BEGIN { "echo x y z" | getline; print NF, $2 }', None),
 ('print to a sorted pipe', '{ print $1 | "sort -r" } END { close("sort -r") }', S),
 ('stdin', '{ n += $1 } END { print n }', '<1\n2\n3\n'),
 ('stdin dash operand', '{ print "s:" $0 }', '- <a\nb\n'),
 ('NF minus one', '{ print $(NF-1), $(1+1) }', S),
 ('field assign grows', 'BEGIN { $3 = "c"; print NF; print }', None),
 ('regex special chars', 'BEGIN { print ("a.b" ~ /a\\.b/), ("axb" ~ /a\\.b/), ("a+b" ~ /a[+]b/), ("tab\there" ~ /\\t/) }', None),
 ('string escapes', 'BEGIN { print "a\\tb\\\\c\\"d\\"" }', None),
 ('uninit in output', 'BEGIN { print a, b[1], length(a) }', None),
 ('multi-dim loop', 'BEGIN { for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) m[i, j] = i * j; for (i = 1; i <= 2; i++) { for (j = 1; j <= 2; j++) printf "%d ", m[i, j]; print "" } }', None),
 ('while with getline file', 'BEGIN { while ((getline l < "data.txt") > 0) { split(l, f); s += f[2] } print s }', None),
 ('printf widths with numbers', 'BEGIN { printf "%5s|%-5s|%5d|%5.1f\\n", 12, 3.5, 7, 2.25 }', None),
 ('big numbers', 'BEGIN { print 2^31, 2^53 + 1, 123456789012, 1e15, 1e16, 12345678901234567890 }', None),
 ('print parenthesised list', 'BEGIN { print("a", "b") }', None),
 ('print with redirect and comparison', 'BEGIN { x = 3; print (x > 2) }', None),
 ('regex on a range of fields', '$2 ~ /^[0-9]+$/ && $2 > 25 { c++ } END { print c + 0 }', S),
 ('RS single char', 'BEGIN { RS = ";" } { print NR ": " $0 }', '<a;b;c\n'),
 ('tolower in condition', 'tolower($1) == "alice" { print "found" }', S),
 ('delete during loop', 'BEGIN { a[1]; a[2]; a[3]; for (k in a) delete a[k]; n = 0; for (k in a) n++; print n }', None),
 ('numeric string fields', '{ x = $1; y = $2; print (x < y) }', '<10 9\n2 10\nabc abd\n'),
 ('length of an array', 'BEGIN { a[1]; a[2]; a["x"]; print length(a); delete a[1]; print length(a) }', None),
 ('missing file exit', '{ print }', 'nosuchfile.txt'),
]
bad = 0
for name, prog, files in cases:
    pre = []
    if prog.startswith('-'):
        opts, prog = prog.split('|', 1); pre = [opts]
        if opts.startswith('-v'): pre = ['-v', opts[2:]]
        elif opts.startswith('-F'): pre = ['-F', opts[2:]]
    stdin = None
    if files and files.startswith('<'): stdin = files[1:].encode().decode('unicode_escape'); files = ''
    elif files and files.startswith('- <'): stdin = files[3:].encode().decode('unicode_escape'); files = '-'
    args = pre + [prog] + (files.split() if files else [])
    res = []
    for prog_path in (GAWK, ME):
        r = subprocess.run([prog_path] + args, cwd=T, capture_output=True, text=True, timeout=30, input=stdin)
        res.append((r.returncode, r.stdout))
    if res[0] != res[1]:
        bad += 1; print('FAIL', name, '\n   awk :', res[0], '\n   ours:', res[1])
if bad: print('awk test: %d of %d cases differ from gawk' % (bad, len(cases))); sys.exit(1)
print('awk test: ok (%d cases, the same as gawk)' % len(cases))
shutil.rmtree(T, True)
