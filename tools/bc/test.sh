#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
B="$PWD/_out/bc"
[ "$("$B" --version)" = "bc $(cat VERSION)" ] || { echo "bc test: --version differs from VERSION"; exit 1; }
t() { got=$(printf '%s\n' "$1" | "$B" ${3:-} 2>&1); [ "$got" = "$2" ] || { echo "bc test: '$1' gave '$got', wanted '$2'"; exit 1; }; }
t '2^10' 1024
t '1+2*3' 7
t '(1+2)*3' 9
t '-2^2' -4
t '2^3^2' 512
t '7/2' 3
t '10%3' 1
t 'sqrt(16)' 4
t 'a=5; a*a' 25
t 'scale=3; 10/3' 3.333
t 'scale=5; 22/7' 3.14285
t 'scale=2; 2^-2' .25
t '1/0' 'bc: divide by zero'
t '2 +' 'bc: the expression ends too soon'
t 's(0)' 0 -l
t '1/8' .125 -l
echo "bc test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
