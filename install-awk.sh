#!/bin/sh
# install-awk.sh -- install awk only (the same as  install.sh awk):
#   curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install-awk.sh | sh
#   (options after `sh -s --`:  --dir DIR   --version X.Y.Z)
set -eu
RAW="${JCMPTOOLS_RAW:-https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main}"
if command -v curl >/dev/null 2>&1; then curl -fsSL "$RAW/install.sh" | sh -s -- awk "$@"; else wget -qO- "$RAW/install.sh" | sh -s -- awk "$@"; fi
