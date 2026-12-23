# awk

The awk language, a POSIX subset, written in Jex: `awk '/x/ { print $1 }' FILE`. For: anyone who cuts and sums text. Assumes nothing.

```
awk '{ print $2, NF }' file            # fields
awk -F: '$3 > 100 { n++ } END { print n }' /etc/passwd
awk '{ c[$1]++ } END { for (w in c) print w, c[w] }' file
awk 'BEGIN { printf "%5.2f\n", 3.14159 }'
```
**Has:** patterns (`BEGIN`, `END`, expressions, `/regex/`, ranges `a,b`), actions, fields (`$0 $1 $NF NF`), variables and arrays (`in`, `delete`, `for (k in a)`, `length(a)`), all the operators (concatenation, `~ !~`, `in`, `?:`, `++ --`, `^`), `print` and `printf` (`%d %i %o %x %X %u %c %s %e %f %g %%`, flags, width, precision, `*`), redirects `> >> |`, `getline` (plain, `var`, `< file`, `"cmd" | getline`), `-F -v -f`, `var=value` operands, and the functions `length substr index split sub gsub match sprintf tolower toupper int sqrt exp log sin cos atan2 rand srand system close fflush`. Numbers are printed as awk does (whole numbers as integers, else `%.6g` with exact rounding).

**Not done yet:** functions of your own (`function f(a) { ... }`), `ENVIRON`, the paragraph mode (`RS = ""`) and `RS` longer than one character, `printf %c` with a number above 255 as UTF-8, `getline` from a file with a record separator other than a new line, `substr` and `printf` follow gawk (a start below 1 is 1). The order of `for (k in a)` is not the order of gawk (nobody may rely on it).

## Install
```
cnf install awk
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s awk     # with curl
```

## A short lesson
1. `printf 'a b\nc d\n' | awk '{ print $2 }'` prints `b` and `d`.
2. `awk 'END { print NR }' file` counts the lines.
3. `awk '{ s += $1 } END { print s }' file` sums the first column.

Test: `sh test.sh` (105 programs run in gawk and in awk; the output and the exit code must be the same).
License: MPL-2.0.
