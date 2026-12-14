#!/bin/sh
# install-unzip.sh -- install unzip only (the same as  install.sh unzip):
#   curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install-unzip.sh | sh
#   (options after `sh -s --`:  --dir DIR   --version X.Y.Z)
set -eu
RAW="${JCMPTOOLS_RAW:-https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main}"
if command -v curl >/dev/null 2>&1; then curl -fsSL "$RAW/install.sh" | sh -s -- unzip "$@"; else wget -qO- "$RAW/install.sh" | sh -s -- unzip "$@"; fi
