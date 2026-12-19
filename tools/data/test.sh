#!/bin/sh
# data: show, cols, where (and or not contains), pick, sort, top, uniq, sum/avg/min/max/median/stats, group, convert, csv with quotes, json in, the pipe, the standard
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null 2>&1
D="$PWD/_out/data"
[ "$("$D" --version)" = "data $(cat VERSION)" ] || { echo "data test: --version differs from VERSION"; exit 1; }
"$D" --help | grep -q "^USAGE" || { echo "data test: --help"; exit 1; }
"$D" --words | grep -q "^cmd   where" || { echo "data test: --words"; exit 1; }
"$D" help where | grep -q "^USAGE" || { echo "data test: help where"; exit 1; }
rc=0; "$D" shw >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "data test: a wrong word must exit 2 (got $rc)"; exit 1; }
"$D" shw 2>&1 | grep -q "did you mean:  data show" || { echo "data test: did you mean"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
printf 'name,kind,price,qty\napple,a,120.5,3\npear,b,80,10\n"plum, red",a,200,1\nfig,c,,4\n' > "$T/s.csv"
fail() { echo "data test: $1"; exit 1; }
[ "$("$D" count "$T/s.csv")" = 4 ] || fail "count"
"$D" show "$T/s.csv" | grep -q "^plum, red  a  *200" || fail "a quoted cell with a comma stays one cell"
"$D" cols "$T/s.csv" | grep -q "^price  *number  (3 of 4 filled)" || fail "cols: kind and filled"
"$D" where "$T/s.csv" 'price>100 and kind=="a"' | grep -c "^apple\|^plum" | grep -q '^2$' || fail "where and"
"$D" where "$T/s.csv" 'kind=="b" or qty>=4' | grep -c "^pear\|^fig" | grep -q '^2$' || fail "where or"
"$D" where "$T/s.csv" 'not kind=="a"' | grep -c "^pear\|^fig" | grep -q '^2$' || fail "where not"
"$D" where "$T/s.csv" 'name contains "PL"' | grep -q "^plum" || fail "where contains (not case sensitive)"
"$D" pick "$T/s.csv" name,qty | head -1 | grep -q "^name  *qty" || fail "pick"
[ "$("$D" sort "$T/s.csv" price --desc | sed -n 3p | cut -c1-9)" = "plum, red" ] || fail "sort desc: the biggest first"
"$D" top "$T/s.csv" qty -n 1 | grep -q "^pear" || fail "top"
[ "$("$D" uniq "$T/s.csv" kind | grep -c '^[a-z]')" = 4 ] || fail "uniq: header + 3 kinds"
[ "$("$D" sum "$T/s.csv" price)" = "400.5" ] || fail "sum"
[ "$("$D" avg "$T/s.csv" price)" = "133.5" ] || fail "avg (an empty cell is left out)"
[ "$("$D" min "$T/s.csv" price)" = 80 ] || fail "min"
[ "$("$D" max "$T/s.csv" price)" = 200 ] || fail "max"
[ "$("$D" median "$T/s.csv" price)" = "120.5" ] || fail "median"
"$D" stats "$T/s.csv" price --json | python3 -I -c "import json,sys; d=json.load(sys.stdin); assert d['count']==3 and d['sum']==400.5 and abs(d['stddev']-49.844759)<1e-5" || fail "stats --json"
"$D" group "$T/s.csv" kind --sum price | grep -q "^a  *2  *320.5" || fail "group"
"$D" convert "$T/s.csv" --to json | python3 -I -c "import json,sys; d=json.load(sys.stdin); assert len(d)==4 and d[0]['name']=='apple' and d[0]['price']==120.5 and d[2]['name']=='plum, red'" || fail "convert to json"
"$D" convert "$T/s.csv" --to json | "$D" convert --to csv | head -2 | tail -1 | grep -q "^apple,a,120.5,3" || fail "json in, csv out (a pipe)"
printf '{"a":1,"b":"x"}\n{"a":2,"b":"y","c":true}\n' > "$T/l.jsonl"
"$D" show "$T/l.jsonl" | head -1 | grep -q "^a  *b  *c" || fail "json lines: the columns of every object"
printf 'a\tb\n1\t2\n' > "$T/t.tsv"
[ "$("$D" sum "$T/t.tsv" b)" = 2 ] || fail "tsv"
rc=0; "$D" where "$T/s.csv" 'nope>1' >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || fail "a missing column must exit 1 (got $rc)"
rc=0; "$D" show "$T/nothing.csv" >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || fail "a missing file must exit 1"
printf 'name,city\napple,Rome\nfig,Oslo\nkiwi,Lima\n' > "$T/c.csv"
"$D" join "$T/s.csv" "$T/c.csv" --on name | head -1 | grep -q "^name  *kind  *price  *qty  *city" || fail "join: the columns"
[ "$("$D" join "$T/s.csv" "$T/c.csv" --on name | grep -c 'Rome\|Oslo')" = 2 ] || fail "join: only the rows with a partner"
[ "$("$D" join "$T/s.csv" "$T/c.csv" --on name --left | grep -c '^[a-z]')" = 5 ] || fail "join --left keeps the others (header + 4)"
rc=0; "$D" join "$T/s.csv" "$T/c.csv" --on nope >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || fail "join on a missing column must exit 1"
echo "data test: ok"
