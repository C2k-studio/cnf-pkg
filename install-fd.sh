#!/bin/sh
# install-fd.sh -- install fd only (the same as  install.sh fd):
#   curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install-fd.sh | sh
#   (options after `sh -s --`:  --dir DIR   --version X.Y.Z)
set -eu
RAW="${JCMPTOOLS_RAW:-https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main}"
if command -v curl >/dev/null 2>&1; then curl -fsSL "$RAW/install.sh" | sh -s -- fd "$@"; else wget -qO- "$RAW/install.sh" | sh -s -- fd "$@"; fi
