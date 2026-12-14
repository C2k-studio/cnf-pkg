#!/bin/sh
# install-vaken.sh -- install vaken only (the same as  install.sh vaken):
#   curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install-vaken.sh | sh
#   (options after `sh -s --`:  --dir DIR   --version X.Y.Z)
set -eu
RAW="${JCMPTOOLS_RAW:-https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main}"
if command -v curl >/dev/null 2>&1; then curl -fsSL "$RAW/install.sh" | sh -s -- vaken "$@"; else wget -qO- "$RAW/install.sh" | sh -s -- vaken "$@"; fi
