#!/bin/sh
# install-simucli.sh -- install simucli only (the same as  install.sh simucli):
#   curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install-simucli.sh | sh
#   (options after `sh -s --`:  --dir DIR   --version X.Y.Z)
set -eu
RAW="${JCMPTOOLS_RAW:-https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main}"
if command -v curl >/dev/null 2>&1; then curl -fsSL "$RAW/install.sh" | sh -s -- simucli "$@"; else wget -qO- "$RAW/install.sh" | sh -s -- simucli "$@"; fi
