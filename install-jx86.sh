#!/bin/sh
# install-jx86.sh -- install jx86 only (the same as  install.sh jx86):
#   curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install-jx86.sh | sh
#   (options after `sh -s --`:  --dir DIR   --version X.Y.Z)
set -eu
RAW="${JCMPTOOLS_RAW:-https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main}"
if command -v curl >/dev/null 2>&1; then curl -fsSL "$RAW/install.sh" | sh -s -- jx86 "$@"; else wget -qO- "$RAW/install.sh" | sh -s -- jx86 "$@"; fi
