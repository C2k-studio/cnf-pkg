#!/bin/sh
# install-simu86.sh -- the old name: simu86 is now called simucli. This installs simucli:
#   curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install-simucli.sh | sh
set -eu
RAW="${JCMPTOOLS_RAW:-https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main}"
echo "simu86 is now called simucli: installing simucli" >&2
if command -v curl >/dev/null 2>&1; then curl -fsSL "$RAW/install.sh" | sh -s -- simucli "$@"; else wget -qO- "$RAW/install.sh" | sh -s -- simucli "$@"; fi
